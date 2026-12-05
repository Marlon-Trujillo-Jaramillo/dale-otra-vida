import 'package:serverpod/serverpod.dart';

import '../common/public_profile.dart';
import '../blocks/blocks.dart';
import '../common/completion.dart';
import '../common/current_profile.dart';
import '../demo/demo_guard.dart';
import '../generated/protocol.dart';
import '../listings/listing_views.dart';
import '../notifications/notify.dart';
import '../push/fcm.dart';
import 'chat_messages.dart';

/// Chat between a listing owner and one interested member.
class ChatEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// Returns the caller's newest 100 conversations, most recent first.
  Future<List<ConversationView>> conversations(Session session) async {
    final profile = await currentProfile(session);
    // Chats with blocked members, in either direction, are not listed.
    final blocked = await blockedIdsFor(session, profile.id!);
    final conversations = await Conversation.db.find(
      session,
      where: (t) {
        final mine =
            t.ownerId.equals(profile.id!) | t.requesterId.equals(profile.id!);
        if (blocked.isEmpty) return mine;
        return mine &
            t.ownerId.notInSet(blocked) &
            t.requesterId.notInSet(blocked);
      },
      orderByList: (t) => [t.lastMessageAt.desc(), t.id.desc()],
      limit: 100,
    );
    return _toViews(session, conversations, profile);
  }

  /// Returns one of the caller's conversations.
  Future<ConversationView> conversation(
    Session session,
    int conversationId,
  ) async {
    final profile = await currentProfile(session);
    final conversation = await _participantConversation(
      session,
      conversationId,
      profile,
    );
    final views = await _toViews(session, [conversation], profile);
    return views.first;
  }

  /// Returns a page of messages, newest first. Pass the id of the oldest
  /// message already loaded as [beforeId] to get the previous page.
  Future<List<ChatMessage>> messages(
    Session session,
    int conversationId, {
    int? beforeId,
    int? limit,
  }) async {
    final profile = await currentProfile(session);
    await _participantConversation(session, conversationId, profile);

    return ChatMessage.db.find(
      session,
      where: (t) => beforeId == null
          ? t.conversationId.equals(conversationId)
          : t.conversationId.equals(conversationId) & (t.id < beforeId),
      // Ids grow with insertion order, so they are a stable page cursor.
      orderByList: (t) => [t.id.desc()],
      limit: (limit ?? 50).clamp(1, 100),
    );
  }

  /// Sends a text message (the default [kind]) or a safe meeting point
  /// proposal.
  Future<ChatMessage> send(
    Session session,
    int conversationId,
    String text, {
    MessageKind? kind,
  }) async {
    await requireNotDemo(session);
    final profile = await currentProfile(session);
    final messageKind = kind ?? MessageKind.text;

    if (messageKind == MessageKind.system) {
      throw NotAllowedException(message: 'Tipo de mensaje no permitido.');
    }
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      throw NotAllowedException(message: 'El mensaje no puede estar vacío.');
    }
    if (trimmed.length > 1000) {
      throw NotAllowedException(message: 'El mensaje es demasiado largo.');
    }

    // Against flooding: nobody types 30 messages a minute.
    final lastMinute = DateTime.now().toUtc().subtract(
      const Duration(minutes: 1),
    );
    final recent = await ChatMessage.db.count(
      session,
      where: (t) => t.senderId.equals(profile.id!) & (t.createdAt > lastMinute),
    );
    if (recent >= 30) {
      throw NotAllowedException(
        message:
            'Vas muy rápido. Espera un momento antes de seguir escribiendo.',
      );
    }

    final (conversation, message, push) = await session.db.transaction((
      transaction,
    ) async {
      final conversation = await _participantConversation(
        session,
        conversationId,
        profile,
        transaction: transaction,
        lock: true,
      );
      await _ensureOpen(session, conversation, transaction);

      final message = await insertChatMessage(
        session,
        conversation,
        senderId: profile.id,
        kind: messageKind,
        text: trimmed,
        transaction: transaction,
      );

      // One "new message" notification per conversation: later messages
      // refresh it (latest preview, unread again, back on top) instead of
      // piling up. The conversation lock makes concurrent sends check one by
      // one.
      final recipientId = conversation.ownerId == profile.id
          ? conversation.requesterId
          : conversation.ownerId;
      final title = 'Nuevo mensaje de ${profile.displayName}';
      final body = messagePreview(messageKind, trimmed);
      final existing = await AppNotification.db.findFirstRow(
        session,
        where: (t) =>
            t.userId.equals(recipientId) &
            t.kind.equals(NotificationKind.newMessage) &
            t.refId.equals(conversationId),
        orderByList: (t) => [t.id.desc()],
        transaction: transaction,
      );
      if (existing == null) {
        await notify(
          session,
          userId: recipientId,
          kind: NotificationKind.newMessage,
          title: title,
          body: body,
          refId: conversationId,
          transaction: transaction,
        );
      } else {
        await AppNotification.db.updateRow(
          session,
          existing.copyWith(
            title: title,
            body: body,
            readAt: null,
            createdAt: DateTime.now().toUtc(),
          ),
          transaction: transaction,
        );
      }
      return (
        conversation,
        message,
        (recipientId: recipientId, title: title, body: body),
      );
    });

    await publishChatMessage(session, conversation, message);
    await sendPush(
      session,
      profileId: push.recipientId,
      title: push.title,
      body: push.body,
      data: {'conversationId': '$conversationId'},
    );

    return message;
  }

  /// Marks the other participant's messages, and the caller's new message
  /// notifications for this conversation, as read.
  Future<void> markRead(Session session, int conversationId) async {
    final profile = await currentProfile(session);
    // The demo is read-only: read marks and typing are dropped, without an error
    // (opening a chat or the notifications must not show "crea tu cuenta").
    if (profile.isDemo) return;
    await _participantConversation(session, conversationId, profile);

    final now = DateTime.now().toUtc();
    await ChatMessage.db.updateWhere(
      session,
      where: (t) =>
          t.conversationId.equals(conversationId) &
          t.senderId.notEquals(profile.id!) &
          t.senderId.notEquals(null) &
          t.readAt.equals(null),
      columnValues: (t) => [t.readAt(now)],
    );
    await AppNotification.db.updateWhere(
      session,
      where: (t) =>
          t.userId.equals(profile.id!) &
          t.kind.equals(NotificationKind.newMessage) &
          t.refId.equals(conversationId) &
          t.readAt.equals(null),
      columnValues: (t) => [t.readAt(now)],
    );
  }

  /// Total unread messages across the caller's conversations.
  Future<int> unreadTotal(Session session) async {
    final profile = await currentProfile(session);
    return unreadTotalFor(session, profile.id!);
  }

  /// Streams new messages of one conversation.
  Stream<ChatMessage> subscribe(Session session, int conversationId) async* {
    final profile = await currentProfile(session);
    await _participantConversation(session, conversationId, profile);
    yield* session.messages.createStream<ChatMessage>(
      chatChannel(conversationId),
    );
  }

  /// Tells the other participant the caller is typing. The app calls it at
  /// most every few seconds while the member types; nothing is stored.
  Future<void> typing(Session session, int conversationId) async {
    final profile = await currentProfile(session);
    // The demo is read-only: read marks and typing are dropped, without an error
    // (opening a chat or the notifications must not show "crea tu cuenta").
    if (profile.isDemo) return;
    await _participantConversation(session, conversationId, profile);
    await session.messages.postMessage(
      _typingChannel(conversationId),
      TypingEvent(profileId: profile.id!),
    );
  }

  /// Streams "typing" events of one conversation, the caller's own included
  /// (the app ignores those).
  Stream<TypingEvent> typingEvents(Session session, int conversationId) async* {
    final profile = await currentProfile(session);
    await _participantConversation(session, conversationId, profile);
    yield* session.messages.createStream<TypingEvent>(
      _typingChannel(conversationId),
    );
  }

  static String _typingChannel(int conversationId) => 'typing-$conversationId';

  /// Streams every new message in any of the caller's conversations.
  Stream<ChatMessage> inbox(Session session) async* {
    final profile = await currentProfile(session);
    yield* session.messages.createStream<ChatMessage>(
      inboxChannel(profile.id!),
    );
  }

  Future<Conversation> _participantConversation(
    Session session,
    int conversationId,
    MemberProfile profile, {
    Transaction? transaction,
    bool lock = false,
  }) async {
    final conversation = await Conversation.db.findById(
      session,
      conversationId,
      transaction: transaction,
      lockMode: lock ? LockMode.forUpdate : null,
    );
    if (conversation == null ||
        (conversation.ownerId != profile.id &&
            conversation.requesterId != profile.id)) {
      throw NotAllowedException(message: 'No participas en esta conversación.');
    }
    final otherId = conversation.ownerId == profile.id
        ? conversation.requesterId
        : conversation.ownerId;
    if (await isBlockedBetween(
      session,
      profile.id!,
      otherId,
      transaction: transaction,
    )) {
      throw NotAllowedException(message: 'No puedes chatear con este usuario.');
    }
    return conversation;
  }

  /// Throws when the listing was withdrawn or the request was rejected.
  Future<void> _ensureOpen(
    Session session,
    Conversation conversation,
    Transaction transaction,
  ) async {
    final listing = await Listing.db.findById(
      session,
      conversation.listingId,
      transaction: transaction,
    );
    final request = await ListingRequest.db.findFirstRow(
      session,
      where: (t) =>
          t.listingId.equals(conversation.listingId) &
          t.requesterId.equals(conversation.requesterId),
      transaction: transaction,
    );
    if (listing == null ||
        listing.status == ListingStatus.withdrawn ||
        request?.status == RequestStatus.rejected) {
      throw NotAllowedException(message: 'Esta conversación está cerrada.');
    }
  }

  Future<List<ConversationView>> _toViews(
    Session session,
    List<Conversation> conversations,
    MemberProfile profile,
  ) async {
    if (conversations.isEmpty) return [];

    final listingIds = conversations.map((c) => c.listingId).toSet();
    final listings = await Listing.db.find(
      session,
      where: (t) => t.id.inSet(listingIds),
    );
    final listingViews = await toViews(session, listings, profile);
    final listingViewById = {
      for (final view in listingViews) view.listing.id!: view,
    };

    final otherIds = {
      for (final c in conversations)
        c.ownerId == profile.id ? c.requesterId : c.ownerId,
    };
    final others = await MemberProfile.db.find(
      session,
      where: (t) => t.id.inSet(otherIds),
    );
    final otherById = {
      for (final other in others) other.id!: other.publicView,
    };

    final unreadByConversationId = await unreadCounts(
      session,
      profile.id!,
      conversations.map((c) => c.id!).toSet(),
    );

    final requesterIds = conversations.map((c) => c.requesterId).toSet();
    final requests = await ListingRequest.db.find(
      session,
      where: (t) =>
          t.listingId.inSet(listingIds) & t.requesterId.inSet(requesterIds),
    );
    final requestByKey = {
      for (final request in requests)
        (request.listingId, request.requesterId): request,
    };

    // Delivered listings the caller has not rated yet.
    final deliveredIds = {
      for (final listing in listings)
        if (isCompletedDelivery(listing)) listing.id!,
    };
    final myReviews = deliveredIds.isEmpty
        ? <Review>[]
        : await Review.db.find(
            session,
            where: (t) =>
                t.listingId.inSet(deliveredIds) &
                t.reviewerId.equals(profile.id!),
          );
    final reviewedIds = myReviews.map((r) => r.listingId).toSet();

    return [
      for (final c in conversations)
        ConversationView(
          conversation: c,
          listing: listingViewById[c.listingId]!,
          other:
              otherById[c.ownerId == profile.id ? c.requesterId : c.ownerId]!,
          isOwner: c.ownerId == profile.id,
          unreadCount: unreadByConversationId[c.id] ?? 0,
          request: requestByKey[(c.listingId, c.requesterId)],
          canReview:
              deliveredIds.contains(c.listingId) &&
              !reviewedIds.contains(c.listingId) &&
              requestByKey[(c.listingId, c.requesterId)]?.status ==
                  RequestStatus.accepted,
        ),
    ];
  }
}
