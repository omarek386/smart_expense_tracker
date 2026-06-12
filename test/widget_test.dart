import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_expense_tracker/main.dart';

void main() {
  testWidgets('App renders splash screen initially', (
    WidgetTester tester,
  ) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ProviderScope(child: MyApp()));

    // Verify that the splash screen loader is visible
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
