import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gate_monitor/widgets/guest_entry_form.dart';
import 'package:gate_monitor/state/guest_list_controller.dart';

void main() {
  testWidgets('GuestEntryForm renders all fields', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: GuestEntryForm(),
          ),
        ),
      ),
    );

    expect(find.text('Guest Name'), findsOneWidget);
    expect(find.text('Apartment'), findsOneWidget);
    expect(find.text('Person Count'), findsOneWidget);
    expect(find.text('Add Guest'), findsOneWidget);
  });

  testWidgets('GuestEntryForm validates required fields', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: GuestEntryForm(),
          ),
        ),
      ),
    );

    // Try to submit without filling fields
    await tester.tap(find.text('Add Guest'));
    await tester.pump();

    // Should show validation errors
    expect(find.text('Guest name is required'), findsOneWidget);
    expect(find.text('Apartment is required'), findsOneWidget);
    expect(find.text('Person count is required'), findsOneWidget);
  });

  testWidgets('GuestEntryForm validates person count >= 1', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: GuestEntryForm(),
          ),
        ),
      ),
    );

    // Fill in fields with invalid person count
    await tester.enterText(find.byType(TextFormField).at(0), 'John Doe');
    await tester.enterText(find.byType(TextFormField).at(1), 'A101');
    await tester.enterText(find.byType(TextFormField).at(2), '0');

    await tester.tap(find.text('Add Guest'));
    await tester.pump();

    expect(find.text('Person count must be at least 1'), findsOneWidget);
  });

  testWidgets('GuestEntryForm submits and clears form', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: GuestEntryForm(),
          ),
        ),
      ),
    );

    // Fill in valid fields
    await tester.enterText(find.byType(TextFormField).at(0), 'John Doe');
    await tester.enterText(find.byType(TextFormField).at(1), 'A101');
    await tester.enterText(find.byType(TextFormField).at(2), '2');

    await tester.tap(find.text('Add Guest'));
    await tester.pumpAndSettle();

    // Form should be cleared
    final nameField = tester.widget<TextFormField>(find.byType(TextFormField).at(0));
    expect(nameField.controller!.text, isEmpty);
  });
}


