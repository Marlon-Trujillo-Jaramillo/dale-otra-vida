import 'dart:io';

import 'package:serverpod_auth_idp_server/core.dart';
import 'package:serverpod_auth_idp_server/providers/google.dart';

import 'src/auth/brevo_email.dart';
import 'src/generated/serverpod.dart';

/// The starting point of the Serverpod server.
void run(List<String> args) async {
  // Initialize Serverpod. The generated Serverpod class is already connected
  // with your project's generated code.
  // Scheduled health checks write to the database every minute, which keeps
  // a free Neon database from ever sleeping; nothing here reads them.
  final pod = Serverpod(
    args,
    configOverride: (config) =>
        config.copyWith(healthCheckInterval: Duration.zero),
  );

  // Initialize authentication services for the server.
  // Token managers will be used to validate and issue authentication keys,
  // and the identity providers will be the authentication options available for users.
  pod.initializeAuthServices(
    tokenManagerBuilders: [
      // Use JWT for authentication keys towards the server.
      JwtConfigFromPasswords(),
    ],
    identityProviderBuilders: [
      // Email/password sign-in. Codes go out through Brevo in production and
      // are logged to the console in development (see brevo_email.dart).
      brevoEmailIdpConfig(),
      // Reads `googleClientSecret` from config/passwords.yaml. A missing or
      // malformed secret turns Google sign-in off instead of crashing the
      // server.
      ?_googleIdpConfig(),
    ],
  );

  // Photos live in the database (free Neon plan, 0.5 GB). Move them to an
  // S3-compatible bucket if they outgrow it.
  pod.addCloudStorage(DatabaseCloudStorage('private'));
  pod.addCloudStorage(DatabaseCloudStorage('public'));

  // Serve the Flutter web app that `serverpod run flutter_build` copies into
  // web/app, for local runs; production serves it from a Render static
  // site instead. The build is plain
  // JS, so the WASM isolation headers are off; they would block the CDN
  // renderer and map tiles.
  final webApp = Directory('web/app');
  if (webApp.existsSync()) {
    pod.webServer.addRoute(FlutterRoute(webApp, enableWasmHeaders: false));
  }

  // Start the server.
  await pod.start();
}

GoogleIdpConfig? _googleIdpConfig() {
  try {
    return GoogleIdpConfigFromPasswords();
  } on Exception catch (e) {
    stderr.writeln('Google sign-in disabled: $e');
    return null;
  }
}
