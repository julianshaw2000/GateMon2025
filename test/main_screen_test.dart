import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gate_monitor/screens/main_screen.dart';

void main() {
  testWidgets('App renders and shows Gate Monitor', (WidgetTester tester) async {
    // Build the app with ProviderScope
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: MainScreen(),
        ),
      ),
    );

    // Verify that "Gate Monitor" text appears in the app
    expect(find.text('Gate Monitor – Mock Mode'), findsWidgets);

    // Verify that the app bar exists
    expect(find.byType(AppBar), findsOneWidget);

    // Verify that the body contains the text
    expect(find.text('Gate Monitor – Mock Mode'), findsAtLeastNWidgets(1));
  });
}

