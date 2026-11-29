import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

import 'demo_seed.dart';

/// Read-only demo account to try the app without registering.
class DemoEndpoint extends Endpoint {
  /// Signs in as the demo member, creating the demo world on first use.
  /// Issues the same JWT tokens as the normal sign-in. The demo member has no
  /// email or Google account, so this is the only way into it, and the server
  /// rejects its writes (see `requireNotDemo`).
  Future<AuthSuccess> signIn(Session session) async {
    final demo = await ensureDemoWorld(session);
    return AuthServices.instance.tokenManager.issueToken(
      session,
      authUserId: demo.authUserId,
      method: 'demo',
      scopes: {},
    );
  }
}
