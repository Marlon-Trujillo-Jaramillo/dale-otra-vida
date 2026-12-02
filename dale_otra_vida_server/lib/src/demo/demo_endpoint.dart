import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

import '../generated/protocol.dart';
import 'demo_seed.dart';

/// Demo sign-ins allowed per minute, for everyone together. Each one issues
/// tokens and stores a refresh token: without a cap, a script calling it in a
/// loop fills that table. Real demo traffic is a few people a minute.
const demoSignInsPerMinute = 20;

final _recentSignIns = <DateTime>[];

/// For tests only.
void resetDemoSignInLimit() => _recentSignIns.clear();

/// In memory, per server process: enough against a loop from one script.
void _countSignIn() {
  final now = DateTime.now();
  _recentSignIns.removeWhere(
    (t) => now.difference(t) >= const Duration(minutes: 1),
  );
  if (_recentSignIns.length >= demoSignInsPerMinute) {
    throw NotAllowedException(
      message: 'La demo está muy concurrida. Intenta de nuevo en un minuto.',
    );
  }
  _recentSignIns.add(now);
}

/// Read-only demo account to try the app without registering.
class DemoEndpoint extends Endpoint {
  /// Signs in as the demo member, creating the demo world on first use.
  /// Issues the same JWT tokens as the normal sign-in. The demo member has no
  /// email or Google account, so this is the only way into it, and the server
  /// rejects its writes (see `requireNotDemo`). Capped at
  /// [demoSignInsPerMinute].
  Future<AuthSuccess> signIn(Session session) async {
    _countSignIn();
    final demo = await ensureDemoWorld(session);
    return AuthServices.instance.tokenManager.issueToken(
      session,
      authUserId: demo.authUserId,
      method: 'demo',
      scopes: {},
    );
  }
}
