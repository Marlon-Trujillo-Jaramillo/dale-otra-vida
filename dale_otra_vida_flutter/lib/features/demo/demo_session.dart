import 'package:dale_otra_vida_flutter/client.dart';
import 'package:flutter/foundation.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

/// Whether the signed-in member is the read-only demo account. The gate sets
/// it from the member's profile, so it also holds after the app restarts.
final ValueNotifier<bool> demoMode = ValueNotifier<bool>(false);

bool _openRegistration = false;

/// True once after the member left the demo to create an account, so the sign
/// in screen opens on the registration step.
bool consumeOpenRegistration() {
  final value = _openRegistration;
  _openRegistration = false;
  return value;
}

/// Signs in as the demo member. A variable so tests can replace it.
Future<void> Function() demoSignIn = () async {
  final auth = await client.demo.signIn();
  await client.auth.updateSignedInUser(auth);
};

/// Ends the demo session and goes back to the sign in screen, on the
/// registration step when [toRegistration] is set.
Future<void> leaveDemo({bool toRegistration = false}) async {
  _openRegistration = toRegistration;
  demoMode.value = false;
  await client.auth.signOutDevice();
}
