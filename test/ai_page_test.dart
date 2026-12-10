import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/ai_page.dart';

class FakeAi implements AiService {
  FakeAi(this.reply);
  final Future<String> Function(String) reply;
  @override
  Future<String> ask(String prompt) => reply(prompt);
}

void main() {
  testWidgets('shows loading then the answer', (tester) async {
    final c = Completer<String>();
    await tester.pumpWidget(
      MaterialApp(home: AiPage(service: FakeAi((_) => c.future))),
    );
    await tester.tap(find.text('Ask'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    c.complete('Visit the waterfront');
    await tester.pumpAndSettle();
    expect(find.text('Visit the waterfront'), findsOneWidget);
  });

  testWidgets('shows an error message when the service fails', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AiPage(service: FakeAi((_) async => throw Exception('boom'))),
      ),
    );
    await tester.tap(find.text('Ask'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Something went wrong'), findsOneWidget);
  });

  testWidgets('shows a timeout message', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AiPage(
          service: FakeAi((_) async => throw TimeoutException('slow')),
        ),
      ),
    );
    await tester.tap(find.text('Ask'));
    await tester.pumpAndSettle();
    expect(find.textContaining('took too long'), findsOneWidget);
  });

  testWidgets('asks for a question when the box is empty', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: AiPage(service: FakeAi((_) async => 'x'))),
    );
    await tester.enterText(find.byType(TextField), '');
    await tester.tap(find.text('Ask'));
    await tester.pump();
    expect(find.text('Please type a question.'), findsOneWidget);
  });
}