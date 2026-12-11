import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/auth_page.dart';

void main() {
  testWidgets('switches between log in and sign up', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AuthPage()));
    expect(find.text('No account? Sign up'), findsOneWidget);

    await tester.tap(find.text('No account? Sign up'));
    await tester.pump();
    expect(find.text('Create account'), findsOneWidget);
    expect(find.text('Have an account? Log in'), findsOneWidget);
  });
}