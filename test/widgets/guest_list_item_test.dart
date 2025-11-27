import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gate_monitor/models/guest_entry.dart';
import 'package:gate_monitor/models/guest_status.dart';
import 'package:gate_monitor/widgets/guest_list_item.dart';

void main() {
  testWidgets('GuestListItem displays entry information', (WidgetTester tester) async {
    final entry = GuestEntry(
      id: 1,
      guestName: 'John Doe',
      apartment: 'A101',
      personCount: 2,
      status: GuestStatus.beach,
      timestamp: DateTime(2024, 1, 1, 12, 30),
    );

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: GuestListItem(entry: entry),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('John Doe'), findsOneWidget);
    expect(find.text('A101 • 2 people'), findsOneWidget);
  });

  testWidgets('GuestListItem shows BEACH status as ON', (WidgetTester tester) async {
    final entry = GuestEntry(
      id: 1,
      guestName: 'John Doe',
      apartment: 'A101',
      personCount: 1,
      status: GuestStatus.beach,
      timestamp: DateTime.now(),
    );

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: GuestListItem(entry: entry),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    final switchWidget = tester.widget<Switch>(find.byType(Switch));
    expect(switchWidget.value, isTrue); // BEACH = ON
  });

  testWidgets('GuestListItem shows CONDO status as OFF', (WidgetTester tester) async {
    final entry = GuestEntry(
      id: 1,
      guestName: 'Jane Doe',
      apartment: 'B202',
      personCount: 1,
      status: GuestStatus.condo,
      timestamp: DateTime.now(),
    );

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: GuestListItem(entry: entry),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    final switchWidget = tester.widget<Switch>(find.byType(Switch));
    expect(switchWidget.value, isFalse); // CONDO = OFF
  });

  testWidgets('GuestListItem opens details dialog on tap', (WidgetTester tester) async {
    final entry = GuestEntry(
      id: 1,
      guestName: 'John Doe',
      apartment: 'A101',
      personCount: 2,
      status: GuestStatus.beach,
      timestamp: DateTime(2024, 1, 1, 12, 30),
    );

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: GuestListItem(entry: entry),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Tap on the list item
    await tester.tap(find.byType(ListTile));
    await tester.pumpAndSettle();

    // Dialog should appear
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('John Doe'), findsWidgets); // In dialog title
    expect(find.text('Apartment: A101'), findsOneWidget);
    expect(find.text('Person Count: 2'), findsOneWidget);
    expect(find.text('Status: BEACH'), findsOneWidget);
  });
}

