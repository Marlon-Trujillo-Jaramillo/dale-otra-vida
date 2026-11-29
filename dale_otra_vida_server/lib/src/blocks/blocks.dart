import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Ids of the members [profileId] cannot interact with: those they blocked
/// and those who blocked them. Blocks work in both directions.
Future<Set<int>> blockedIdsFor(
  Session session,
  int profileId, {
  Transaction? transaction,
}) async {
  final rows = await Block.db.find(
    session,
    where: (t) => t.blockerId.equals(profileId) | t.blockedId.equals(profileId),
    transaction: transaction,
  );
  return {
    for (final row in rows)
      if (row.blockerId == profileId) row.blockedId else row.blockerId,
  };
}

/// Whether there is a block between [a] and [b], in either direction.
Future<bool> isBlockedBetween(
  Session session,
  int a,
  int b, {
  Transaction? transaction,
}) async {
  final count = await Block.db.count(
    session,
    where: (t) =>
        (t.blockerId.equals(a) & t.blockedId.equals(b)) |
        (t.blockerId.equals(b) & t.blockedId.equals(a)),
    transaction: transaction,
  );
  return count > 0;
}
