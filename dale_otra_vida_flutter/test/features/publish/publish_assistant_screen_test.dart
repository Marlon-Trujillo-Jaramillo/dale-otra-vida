import 'package:dale_otra_vida_client/dale_otra_vida_client.dart';
import 'package:dale_otra_vida_flutter/core/theme/app_theme.dart';
import 'package:dale_otra_vida_flutter/features/publish/publish_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  final member = MemberProfile(
    id: 1,
    authUserId: UuidValue.fromString('00000000-0000-0000-0000-000000000001'),
    displayName: 'Daniela',
    neighborhood: 'Laureles',
    ratingAvg: 4.6,
    reviewCount: 12,
    deliveryCount: 9,
    isVerified: true,
  );

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: PublishScreen(profile: member),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('"Llenar por mí" completa título, descripción y precio', (
    tester,
  ) async {
    await pump(tester);
    await tester.enterText(
      find.widgetWithText(
        TextField,
        'Ej: licuadora Oster casi nueva, la regalo',
      ),
      'Vendo licuadora Oster casi nueva, 80 mil',
    );
    await tester.pump();
    await tester.tap(find.text('Llenar por mí'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Licuadora Oster'), findsOneWidget);
    expect(find.text('Vendo licuadora Oster casi nueva, 80 mil'), findsWidgets);
    expect(find.textContaining('80.000'), findsOneWidget);
    expect(find.textContaining('Revisa lo que llené'), findsOneWidget);
  });

  testWidgets('avisa si la descripción trae un teléfono', (tester) async {
    await pump(tester);
    expect(find.textContaining('no lo publiques'), findsNothing);
    await tester.enterText(
      find.widgetWithText(TextField, 'Describe el artículo, su uso, estado...'),
      'Escríbeme al 300 123 4567',
    );
    await tester.pump();
    expect(find.textContaining('un número de teléfono'), findsOneWidget);
  });
}
