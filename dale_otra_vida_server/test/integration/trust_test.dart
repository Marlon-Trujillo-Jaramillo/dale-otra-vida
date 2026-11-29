import 'dart:math' as math;
import 'dart:typed_data';

import 'package:serverpod_auth_idp_server/core.dart';
import 'package:test/test.dart';

import 'package:dale_otra_vida_server/src/generated/protocol.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given reports and blocks', (sessionBuilder, endpoints) {
    late TestSessionBuilder ana;
    late TestSessionBuilder luis;
    late TestSessionBuilder caro;
    late TestSessionBuilder dani;
    late MemberProfile anaProfile;
    late MemberProfile luisProfile;
    late MemberProfile caroProfile;

    Future<(TestSessionBuilder, MemberProfile)> member(String name) async {
      final authUser = await AuthUser.db.insertRow(
        sessionBuilder.build(),
        AuthUser(scopeNames: {}),
      );
      final builder = sessionBuilder.copyWith(
        authentication: AuthenticationOverride.authenticationInfo(
          authUser.id!.uuid,
          {},
        ),
      );
      final profile = await endpoints.profile.saveMe(
        builder,
        displayName: name,
        latitude: 6.25,
        longitude: -75.56,
      );
      return (builder, profile);
    }

    String uuid() {
      final random = math.Random.secure();
      final bytes = List<int>.generate(16, (_) => random.nextInt(256));
      bytes[6] = (bytes[6] & 0x0F) | 0x40;
      bytes[8] = (bytes[8] & 0x3F) | 0x80;
      final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
      return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
          '${hex.substring(12, 16)}-${hex.substring(16, 20)}-'
          '${hex.substring(20, 32)}';
    }

    /// A donation owned by Ana.
    Future<ListingView> anasListing() async {
      final path = 'listings/${anaProfile.id}/${uuid()}.jpg';
      await ana.build().storage.storeFile(
        storageId: 'public',
        path: path,
        byteData: ByteData(8),
      );
      return endpoints.listing.create(
        ana,
        Listing(
          ownerId: 0,
          title: 'Silla de escritorio',
          description: 'Descripción de prueba suficientemente larga.',
          type: ListingType.donate,
          category: Category.furniture,
          condition: ItemCondition.good,
          photoUrls: [path],
          neighborhood: 'Robledo',
          latitude: 6.25,
          longitude: -75.56,
        ),
      );
    }

    Future<List<int>> feedIds(TestSessionBuilder who) async {
      final views = await endpoints.listing.feed(who, limit: 50, offset: 0);
      return [for (final v in views) v.listing.id!];
    }

    setUp(() async {
      (ana, anaProfile) = await member('Ana');
      (luis, luisProfile) = await member('Luis');
      (caro, caroProfile) = await member('Caro');
      (dani, _) = await member('Dani');
    });

    final denied = throwsA(isA<NotAllowedException>());

    group('report.create', () {
      test('accepts each fixed reason with an optional comment', () async {
        final view = await anasListing();
        final targets = <ReportReason, ({int? user, int? listing})>{
          ReportReason.scam: (user: null, listing: view.listing.id),
          ReportReason.prohibited: (user: null, listing: view.listing.id),
          ReportReason.harassment: (user: anaProfile.id, listing: null),
          ReportReason.noShow: (user: anaProfile.id, listing: view.listing.id),
        };
        expect(targets.keys, unorderedEquals(ReportReason.values));
        final reporters = [luis, caro, dani, luis];
        var i = 0;
        for (final entry in targets.entries) {
          final report = await endpoints.report.create(
            reporters[i++],
            entry.key,
            reportedUserId: entry.value.user,
            listingId: entry.value.listing,
          );
          expect(report.reason, entry.key);
        }
        final withDetails = await endpoints.report.create(
          caro,
          ReportReason.noShow,
          reportedUserId: anaProfile.id,
          details: ' No llegó ',
        );
        expect(withDetails.details, 'No llegó');
      });

      test('rejects comments over 500 characters', () async {
        await expectLater(
          endpoints.report.create(
            luis,
            ReportReason.scam,
            reportedUserId: anaProfile.id,
            details: 'a' * 501,
          ),
          denied,
        );
        final ok = await endpoints.report.create(
          luis,
          ReportReason.scam,
          reportedUserId: anaProfile.id,
          details: 'a' * 500,
        );
        expect(ok.details, hasLength(500));
      });

      test('cannot report yourself or your own listing', () async {
        final view = await anasListing();
        await expectLater(
          endpoints.report.create(
            ana,
            ReportReason.scam,
            reportedUserId: anaProfile.id,
          ),
          denied,
        );
        await expectLater(
          endpoints.report.create(
            ana,
            ReportReason.scam,
            listingId: view.listing.id,
          ),
          denied,
        );
      });

      test('the same report again does not add up', () async {
        final view = await anasListing();
        final id = view.listing.id!;
        final first = await endpoints.report.create(
          luis,
          ReportReason.scam,
          listingId: id,
        );
        for (var i = 0; i < 4; i++) {
          final again = await endpoints.report.create(
            luis,
            ReportReason.scam,
            listingId: id,
          );
          expect(again.id, first.id);
        }
        // Another report by the same member on the same listing, even with
        // another target shape, still counts as one reporter.
        await endpoints.report.create(
          luis,
          ReportReason.harassment,
          listingId: id,
          reportedUserId: anaProfile.id,
        );
        await endpoints.report.create(caro, ReportReason.scam, listingId: id);

        expect(await endpoints.listing.byId(luis, id), isNotNull);
        expect(await feedIds(luis), contains(id));
      });
    });

    group('hidden after 3 reports', () {
      test('3 different reporters hide it; the owner still sees it', () async {
        final view = await anasListing();
        final id = view.listing.id!;
        await endpoints.report.create(luis, ReportReason.scam, listingId: id);
        await endpoints.report.create(caro, ReportReason.scam, listingId: id);
        expect(await feedIds(dani), contains(id));

        await endpoints.report.create(dani, ReportReason.scam, listingId: id);

        expect(await feedIds(dani), isNot(contains(id)));
        expect(await feedIds(luis), isNot(contains(id)));
        expect(await endpoints.listing.byId(luis, id), isNull);
        final area = await endpoints.listing.inArea(
          luis,
          south: 6.2,
          west: -75.6,
          north: 6.3,
          east: -75.5,
        );
        expect(area.map((v) => v.listing.id), isNot(contains(id)));
        await expectLater(
          endpoints.request.create(dani, id),
          throwsArgumentError,
        );

        final own = await endpoints.listing.byId(ana, id);
        expect(own!.listing.hidden, isTrue);
        final mine = await endpoints.listing.mine(ana);
        expect(mine.map((v) => v.listing.id), contains(id));
        final seenByOthers = await endpoints.profile.publicProfile(
          luis,
          anaProfile.id!,
        );
        expect(seenByOthers.listings, isEmpty);
        final seenByOwner = await endpoints.profile.publicProfile(
          ana,
          anaProfile.id!,
        );
        expect(seenByOwner.listings, hasLength(1));
      });

      test('2 reports do not hide it', () async {
        final view = await anasListing();
        final id = view.listing.id!;
        await endpoints.report.create(luis, ReportReason.scam, listingId: id);
        await endpoints.report.create(caro, ReportReason.scam, listingId: id);
        expect(await feedIds(dani), contains(id));
        final seen = await endpoints.listing.byId(dani, id);
        expect(seen!.listing.hidden, isFalse);
      });

      test('reports against a user alone do not hide listings', () async {
        final view = await anasListing();
        for (final reporter in [luis, caro, dani]) {
          await endpoints.report.create(
            reporter,
            ReportReason.harassment,
            reportedUserId: anaProfile.id,
          );
        }
        expect(await feedIds(luis), contains(view.listing.id));
      });
    });

    group('block', () {
      test('cannot block yourself or an unknown member', () async {
        await expectLater(endpoints.block.block(ana, anaProfile.id!), denied);
        await expectLater(endpoints.block.block(ana, 999999), denied);
      });

      test('blocking twice keeps one block; unblock removes it', () async {
        await endpoints.block.block(ana, luisProfile.id!);
        await endpoints.block.block(ana, luisProfile.id!);
        final list = await endpoints.block.mine(ana);
        expect(list.map((m) => m.id), [luisProfile.id]);
        expect(list.single.latitude, isNull);
        expect(await endpoints.block.mine(luis), isEmpty);

        await endpoints.block.unblock(ana, luisProfile.id!);
        expect(await endpoints.block.mine(ana), isEmpty);
        await endpoints.block.unblock(ana, luisProfile.id!);
      });

      test('listings disappear in both directions', () async {
        final view = await anasListing();
        final id = view.listing.id!;
        expect(await feedIds(luis), contains(id));

        // Luis blocks Ana: he stops seeing her listings.
        await endpoints.block.block(luis, anaProfile.id!);
        expect(await feedIds(luis), isNot(contains(id)));
        expect(await endpoints.listing.byId(luis, id), isNull);
        final profile = await endpoints.profile.publicProfile(
          luis,
          anaProfile.id!,
        );
        expect(profile.listings, isEmpty);
        expect(await feedIds(caro), contains(id));

        await endpoints.block.unblock(luis, anaProfile.id!);
        expect(await feedIds(luis), contains(id));

        // Ana blocks Luis: he cannot see her listings either.
        await endpoints.block.block(ana, luisProfile.id!);
        expect(await feedIds(luis), isNot(contains(id)));
        expect(await endpoints.listing.byId(luis, id), isNull);
        await expectLater(
          endpoints.request.create(luis, id),
          throwsArgumentError,
        );
        expect(await endpoints.listing.byId(ana, id), isNotNull);
      });

      test(
        'listings of the blocked member disappear for the blocker',
        () async {
          final view = await anasListing();
          await endpoints.block.block(ana, luisProfile.id!);
          // Luis's own listing is hidden from Ana: she is the blocker.
          final path = 'listings/${luisProfile.id}/${uuid()}.jpg';
          await luis.build().storage.storeFile(
            storageId: 'public',
            path: path,
            byteData: ByteData(8),
          );
          final luisListing = await endpoints.listing.create(
            luis,
            view.listing.copyWith(ownerId: 0, id: null, photoUrls: [path]),
          );
          expect(await feedIds(ana), isNot(contains(luisListing.listing.id)));
          expect(
            await endpoints.listing.byId(ana, luisListing.listing.id!),
            isNull,
          );
          expect(await feedIds(caro), contains(luisListing.listing.id));
        },
      );

      test('the blocked member cannot chat, the chat is not listed', () async {
        final view = await anasListing();
        await endpoints.request.create(luis, view.listing.id!);
        final conversationId = (await endpoints.chat.conversations(
          luis,
        )).single.conversation.id!;
        await endpoints.chat.send(luis, conversationId, 'Hola');

        await endpoints.block.block(ana, luisProfile.id!);

        await expectLater(
          endpoints.chat.send(luis, conversationId, 'Hola otra vez'),
          denied,
        );
        await expectLater(
          endpoints.chat.send(ana, conversationId, 'Hola'),
          denied,
        );
        await expectLater(
          endpoints.chat.messages(luis, conversationId),
          denied,
        );
        await expectLater(
          endpoints.chat.conversation(luis, conversationId),
          denied,
        );
        expect(await endpoints.chat.conversations(ana), isEmpty);
        expect(await endpoints.chat.conversations(luis), isEmpty);
        expect(await endpoints.chat.unreadTotal(ana), 0);

        await endpoints.block.unblock(ana, luisProfile.id!);
        await endpoints.chat.send(luis, conversationId, 'Gracias');
        expect(await endpoints.chat.conversations(ana), hasLength(1));
      });

      test('the owner no longer sees requests from a blocked member', () async {
        final view = await anasListing();
        final id = view.listing.id!;
        await endpoints.request.create(luis, id);
        await endpoints.request.create(caro, id);
        expect(await endpoints.request.forListing(ana, id), hasLength(2));

        await endpoints.block.block(ana, luisProfile.id!);

        final left = await endpoints.request.forListing(ana, id);
        expect(left.map((r) => r.requester.id), [caroProfile.id]);
        expect(await endpoints.request.mine(luis), isEmpty);
      });
    });
  });
}
