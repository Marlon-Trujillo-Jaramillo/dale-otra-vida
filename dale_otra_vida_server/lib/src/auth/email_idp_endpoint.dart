import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart';
import 'package:serverpod_auth_idp_server/providers/google.dart'
    show GoogleAccount;

import '../common/sliding_limit.dart';
import '../generated/protocol.dart';

/// Each sign-up start sends an email: without a cap, a script could send
/// thousands to other people's addresses and spend the email quota.
final _registrationsPerEmail = SlidingLimit(
  max: 3,
  window: const Duration(hours: 1),
);
final _registrationsTotal = SlidingLimit(
  max: 60,
  window: const Duration(hours: 1),
);

/// For tests only.
void resetRegistrationLimits() {
  _registrationsPerEmail.reset();
  _registrationsTotal.reset();
}

/// By extending [EmailIdpBaseEndpoint], the email identity provider endpoints
/// are made available on the server and enable the corresponding sign-in widget
/// on the client.
class EmailIdpEndpoint extends EmailIdpBaseEndpoint {
  /// Capped per email and in total (see [_registrationsPerEmail]). Someone who
  /// already signs in with Google would otherwise get a second, separate
  /// account here: point them to Google instead.
  @override
  Future<UuidValue> startRegistration(
    Session session, {
    required String email,
  }) async {
    final normalized = email.trim().toLowerCase();
    if (!_registrationsPerEmail.tryHit(normalized) ||
        !_registrationsTotal.tryHit('all')) {
      throw NotAllowedException(
        message:
            'Demasiados intentos de registro. Intenta de nuevo en una hora.',
      );
    }
    final google = await GoogleAccount.db.findFirstRow(
      session,
      where: (t) => t.email.equals(email.trim().toLowerCase()),
    );
    if (google != null) {
      throw NotAllowedException(
        message:
            'Este correo ya tiene cuenta con Google. Toca «Continuar con '
            'Google» para entrar.',
      );
    }
    return super.startRegistration(session, email: email);
  }
}
