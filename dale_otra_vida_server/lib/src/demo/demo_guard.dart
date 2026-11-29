import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

import '../generated/protocol.dart';

/// Message the app shows when the demo account tries to write.
const demoBlockedMessage = 'Estás en la demo: crea tu cuenta para hacer esto';

/// Throws [DemoModeException] when the caller is the read-only demo member.
///
/// Call it first in every endpoint method that writes. Anonymous callers and
/// callers without a profile pass: the endpoint's own checks handle them.
Future<void> requireNotDemo(Session session) async {
  final authUserId = session.authenticated?.authUserId;
  if (authUserId == null) return;
  final demo = await MemberProfile.db.count(
    session,
    where: (t) => t.authUserId.equals(authUserId) & t.isDemo.equals(true),
  );
  if (demo > 0) throw DemoModeException(message: demoBlockedMessage);
}
