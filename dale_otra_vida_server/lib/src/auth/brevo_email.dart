import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart';

/// Email login settings that send the verification codes through Brevo's
/// HTTP API (Render's free plan blocks SMTP).
///
/// Production reads the passwords `brevoApiKey` and `brevoSender` (a sender
/// address verified in Brevo). In development and test the code is only
/// shown in the console, as before. Sending is best-effort: a failure is
/// logged and never thrown, so it neither breaks sign-up nor reveals whether
/// an account exists during a password reset.
EmailIdpConfigFromPasswords brevoEmailIdpConfig({http.Client? client}) {
  final httpClient = client ?? http.Client();
  return EmailIdpConfigFromPasswords(
    sendRegistrationVerificationCode:
        (
          session, {
          required email,
          required accountRequestId,
          required verificationCode,
          required transaction,
        }) => _send(
          session,
          httpClient,
          email: email,
          code: verificationCode,
          subject: 'Tu código para crear la cuenta',
        ),
    sendPasswordResetVerificationCode:
        (
          session, {
          required email,
          required passwordResetRequestId,
          required verificationCode,
          required transaction,
        }) => _send(
          session,
          httpClient,
          email: email,
          code: verificationCode,
          subject: 'Tu código para cambiar la contraseña',
        ),
    sendOtpLoginVerificationCode:
        (
          session, {
          required email,
          required otpLoginRequestId,
          required verificationCode,
          required transaction,
        }) => _send(
          session,
          httpClient,
          email: email,
          code: verificationCode,
          subject: 'Tu código para entrar',
        ),
  );
}

Future<void> _send(
  Session session,
  http.Client client, {
  required String email,
  required String code,
  required String subject,
}) async {
  final pod = Serverpod.instance;
  if (pod.runMode == ServerpodRunMode.development ||
      pod.runMode == ServerpodRunMode.test) {
    session.alert('$subject ($email): <$code>');
    return;
  }

  try {
    final apiKey = pod.getPassword('brevoApiKey');
    final sender = pod.getPassword('brevoSender');
    if (apiKey == null || sender == null) {
      throw StateError('brevoApiKey or brevoSender is not set');
    }
    final response = await client
        .post(
          Uri.parse('https://api.brevo.com/v3/smtp/email'),
          headers: {
            'api-key': apiKey,
            'content-type': 'application/json',
            'accept': 'application/json',
          },
          body: jsonEncode({
            'sender': {'name': 'Dale Otra Vida', 'email': sender},
            'to': [
              {'email': email},
            ],
            'subject': '$subject: $code',
            'textContent':
                'Tu código de Dale Otra Vida es: $code\n\n'
                'Vence en unos minutos. Si no lo pediste, ignora este correo.',
          }),
        )
        .timeout(const Duration(seconds: 10));
    if (response.statusCode >= 300) {
      throw http.ClientException(
        'Brevo answered ${response.statusCode}: ${response.body}',
      );
    }
  } catch (e, stackTrace) {
    session.log(
      'Failed to send "$subject" email via Brevo to $email.',
      level: LogLevel.error,
      exception: e,
      stackTrace: stackTrace,
    );
  }
}
