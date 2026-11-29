import 'package:serverpod/serverpod.dart';

import '../common/current_profile.dart';
import '../demo/demo_guard.dart';
import '../generated/protocol.dart';

/// Blocking members: nobody blocked can write to you or see your listings,
/// and you stop seeing theirs.
class BlockEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// Blocks [userId]. Blocking twice does nothing.
  Future<void> block(Session session, int userId) async {
    await requireNotDemo(session);
    final profile = await currentProfile(session);
    if (userId == profile.id) {
      throw NotAllowedException(message: 'No puedes bloquearte a ti mismo.');
    }
    if (await MemberProfile.db.findById(session, userId) == null) {
      throw NotAllowedException(message: 'Usuario no encontrado.');
    }
    final existing = await Block.db.findFirstRow(
      session,
      where: (t) =>
          t.blockerId.equals(profile.id!) & t.blockedId.equals(userId),
    );
    if (existing != null) return;
    await Block.db.insertRow(
      session,
      Block(blockerId: profile.id!, blockedId: userId),
    );
  }

  /// Unblocks [userId]. Does nothing if they were not blocked.
  Future<void> unblock(Session session, int userId) async {
    await requireNotDemo(session);
    final profile = await currentProfile(session);
    await Block.db.deleteWhere(
      session,
      where: (t) =>
          t.blockerId.equals(profile.id!) & t.blockedId.equals(userId),
    );
  }

  /// Members the caller blocked, newest block first, without coordinates.
  Future<List<MemberProfile>> mine(Session session) async {
    final profile = await currentProfile(session);
    final blocks = await Block.db.find(
      session,
      where: (t) => t.blockerId.equals(profile.id!),
      orderByList: (t) => [t.createdAt.desc(), t.id.desc()],
    );
    if (blocks.isEmpty) return [];
    final members = await MemberProfile.db.find(
      session,
      where: (t) => t.id.inSet(blocks.map((b) => b.blockedId).toSet()),
    );
    final byId = {for (final m in members) m.id!: m};
    return [
      for (final b in blocks)
        if (byId[b.blockedId] case final m?)
          m.copyWith(latitude: null, longitude: null),
    ];
  }
}
