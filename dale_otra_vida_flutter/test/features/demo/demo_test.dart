import 'package:dale_otra_vida_client/dale_otra_vida_client.dart';
import 'package:dale_otra_vida_flutter/client.dart';
import 'package:dale_otra_vida_flutter/core/theme/app_theme.dart';
import 'package:dale_otra_vida_flutter/features/auth/auth_screen.dart';
import 'package:dale_otra_vida_flutter/features/blocks/block_actions.dart';
import 'package:dale_otra_vida_flutter/features/demo/demo_banner.dart';
import 'package:dale_otra_vida_flutter/features/demo/demo_session.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    GoogleFonts.config.allowRuntimeFetching = false;
    client = Client('http://localhost:8080');
  });

  void setPhone(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  group('sign in screen', () {
    testWidgets('has the "Explorar la demo" button and calls demo sign in', (
      tester,
    ) async {
      setPhone(tester);
      var calls = 0;
      final original = demoSignIn;
      demoSignIn = () async => calls++;
      addTearDown(() => demoSignIn = original);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: AuthScreen(controller: EmailAuthController(client: client)),
        ),
      );
      await tester.pumpAndSettle();

      final button = find.text('Explorar la demo');
      expect(button, findsOneWidget);
      await tester.ensureVisible(button);
      await tester.tap(button);
      // The spinner stays until the gate swaps the screen, so don't settle.
      await tester.pump();

      expect(calls, 1);
    });

    testWidgets('shows a friendly message when the demo cannot open', (
      tester,
    ) async {
      setPhone(tester);
      final original = demoSignIn;
      demoSignIn = () async => throw Exception('offline');
      addTearDown(() => demoSignIn = original);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: AuthScreen(controller: EmailAuthController(client: client)),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Explorar la demo'));
      await tester.tap(find.text('Explorar la demo'));
      await tester.pumpAndSettle();

      expect(
        find.text('No pudimos abrir la demo. Inténtalo de nuevo.'),
        findsOneWidget,
      );
    });
  });

  group('DemoBannerHost', () {
    Future<void> pump(
      WidgetTester tester,
      ValueNotifier<bool> inDemo,
      VoidCallback onCreate,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: Text('contenido')),
          builder: (context, child) => DemoBannerHost(
            listenable: inDemo,
            onCreateAccount: onCreate,
            child: child,
          ),
        ),
      );
    }

    testWidgets('is hidden outside the demo', (tester) async {
      await pump(tester, ValueNotifier(false), () {});
      expect(find.text('Estás en la demo'), findsNothing);
      expect(find.text('contenido'), findsOneWidget);
    });

    testWidgets('shows above the app and "Crear cuenta" leaves the demo', (
      tester,
    ) async {
      var taps = 0;
      final inDemo = ValueNotifier(true);
      await pump(tester, inDemo, () => taps++);

      expect(find.text('Estás en la demo'), findsOneWidget);
      expect(find.text('contenido'), findsOneWidget);

      await tester.tap(find.text('Crear cuenta'));
      expect(taps, 1);

      inDemo.value = false;
      await tester.pump();
      expect(find.text('Estás en la demo'), findsNothing);
    });
  });

  testWidgets('a write refused by the demo shows the friendly message', (
    tester,
  ) async {
    const message = 'Estás en la demo: crea tu cuenta para hacer esto';
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => confirmAndBlock(
                context,
                userId: 9,
                displayName: 'Luis',
                block: (_) async => throw DemoModeException(message: message),
              ),
              child: const Text('abrir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bloquear'));
    await tester.pumpAndSettle();

    expect(find.text(message), findsOneWidget);
    expect(find.text('No pudimos bloquear. Inténtalo de nuevo.'), findsNothing);
  });
}
