import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/booking_form_page.dart';
import 'package:integration_test/integration_test.dart';

Finder field(String label) => find.widgetWithText(TextFormField, label);

/// Scrolls the widget into view first, because a phone screen is short.
Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('empty form shows errors and does not continue', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: BookingFormPage(saveReservation: (_) async {})),
    );
    await tester.pumpAndSettle();

    await tapVisible(tester, find.text('Reserve'));

    expect(find.text('Please enter your name'), findsOneWidget);
    expect(find.text('Choose Your Room'), findsNothing);
  });

  testWidgets('guest books a room and reaches Choose Your Room',
      (tester) async {
    Map<String, dynamic>? saved;
    await tester.pumpWidget(
      MaterialApp(
        home: BookingFormPage(saveReservation: (data) async => saved = data),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(field('Guest name'), 'Ali Hassan');
    await tester.enterText(field('Phone number'), '0123456789');
    await tapVisible(tester, find.text('Choose check-in date'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byType(CheckboxListTile));
    await tapVisible(tester, find.text('Reserve'));

    expect(find.text('Choose Your Room'), findsOneWidget);
    expect(saved?['guestName'], 'Ali Hassan');
  });
}