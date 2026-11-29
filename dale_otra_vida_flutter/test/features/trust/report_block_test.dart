import 'package:dale_otra_vida_client/dale_otra_vida_client.dart';
import 'package:dale_otra_vida_flutter/features/blocks/block_actions.dart';
import 'package:dale_otra_vida_flutter/features/blocks/blocked_users_screen.dart';
import 'package:dale_otra_vida_flutter/features/reports/report_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

MemberProfile member(int id, String name) => MemberProfile(
  id: id,
  authUserId: UuidValue.fromString(
    '00000000-0000-4000-8000-${id.toString().padLeft(12, '0')}',
  ),
  displayName: name,
  createdAt: DateTime(2026),
);

void main() {
  group('ReportForm', () {
    testWidgets('lists the four fixed reasons and needs one to send', (
      tester,
    ) async {
      var sent = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ReportForm(
              title: 'Reportar publicación',
              listingId: 1,
              onSend: (reason, {reportedUserId, listingId, details}) async {
                sent = true;
              },
            ),
          ),
        ),
      );
      for (final reason in ReportReason.values) {
        expect(find.text(reportReasonLabel(reason)), findsOneWidget);
      }
      expect(ReportReason.values, hasLength(4));
      await tester.tap(find.text('Enviar reporte'));
      await tester.pump();
      expect(sent, isFalse);
    });

    testWidgets('sends the chosen reason and the comment', (tester) async {
      ReportReason? sentReason;
      String? sentDetails;
      int? sentListing;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ReportForm(
              title: 'Reportar publicación',
              listingId: 7,
              reportedUserId: 3,
              onSend: (reason, {reportedUserId, listingId, details}) async {
                sentReason = reason;
                sentDetails = details;
                sentListing = listingId;
              },
            ),
          ),
        ),
      );
      await tester.tap(find.text('Estafa o pide datos bancarios'));
      await tester.pump();
      await tester.enterText(find.byType(TextField), ' Pide dinero ');
      await tester.tap(find.text('Enviar reporte'));
      await tester.pumpAndSettle();

      expect(sentReason, ReportReason.scam);
      expect(sentDetails, 'Pide dinero');
      expect(sentListing, 7);
    });

    testWidgets('shows the server message when the report is refused', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ReportForm(
              title: 'Reportar usuario',
              reportedUserId: 3,
              onSend: (reason, {reportedUserId, listingId, details}) async {
                throw NotAllowedException(
                  message: 'No puedes reportarte a ti mismo.',
                );
              },
            ),
          ),
        ),
      );
      await tester.tap(find.text('No se presentó'));
      await tester.pump();
      await tester.tap(find.text('Enviar reporte'));
      await tester.pumpAndSettle();

      expect(find.text('No puedes reportarte a ti mismo.'), findsOneWidget);
    });

    testWidgets('limits the comment to 500 characters', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ReportForm(
              title: 'Reportar',
              reportedUserId: 3,
              onSend: (reason, {reportedUserId, listingId, details}) async {},
            ),
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), 'a' * 600);
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.controller!.text.length, 500);
    });
  });

  group('confirmAndBlock', () {
    Future<void> openDialog(
      WidgetTester tester,
      BlockSender block,
      List<bool> result,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async => result.add(
                  await confirmAndBlock(
                    context,
                    userId: 9,
                    displayName: 'Luis',
                    block: block,
                  ),
                ),
                child: const Text('abrir'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
    }

    testWidgets('blocks after confirming', (tester) async {
      final blocked = <int>[];
      final result = <bool>[];
      await openDialog(tester, (id) async => blocked.add(id), result);
      expect(find.text('¿Bloquear a Luis?'), findsOneWidget);

      await tester.tap(find.text('Bloquear'));
      await tester.pumpAndSettle();

      expect(blocked, [9]);
      expect(result, [true]);
      expect(find.text('Bloqueaste a Luis.'), findsOneWidget);
    });

    testWidgets('does nothing when cancelled', (tester) async {
      final blocked = <int>[];
      final result = <bool>[];
      await openDialog(tester, (id) async => blocked.add(id), result);

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      expect(blocked, isEmpty);
      expect(result, [false]);
    });

    testWidgets('shows an error when the server refuses', (tester) async {
      final result = <bool>[];
      await openDialog(tester, (id) async {
        throw NotAllowedException(message: 'No puedes bloquearte a ti mismo.');
      }, result);
      await tester.tap(find.text('Bloquear'));
      await tester.pumpAndSettle();

      expect(result, [false]);
      expect(find.text('No puedes bloquearte a ti mismo.'), findsOneWidget);
    });
  });

  group('BlockedUsersScreen', () {
    testWidgets('lists blocked members and unblocks one', (tester) async {
      final unblocked = <int>[];
      await tester.pumpWidget(
        MaterialApp(
          home: BlockedUsersScreen(
            load: () async => [member(1, 'Luis'), member(2, 'Caro')],
            unblock: (id) async => unblocked.add(id),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Luis'), findsOneWidget);
      expect(find.text('Caro'), findsOneWidget);

      await tester.tap(find.text('Desbloquear').first);
      await tester.pumpAndSettle();

      expect(unblocked, [1]);
      expect(find.text('Luis'), findsNothing);
      expect(find.text('Caro'), findsOneWidget);
    });

    testWidgets('shows an empty state', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: BlockedUsersScreen(
            load: () async => [],
            unblock: (id) async {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('No has bloqueado a nadie'), findsOneWidget);
    });
  });
}
