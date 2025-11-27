import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gate_monitor/data/sqlite_guest_repository.dart';
import 'package:gate_monitor/models/guest_entry.dart';
import 'package:gate_monitor/models/guest_status.dart';
import 'package:gate_monitor/screens/main_screen.dart';
import 'package:gate_monitor/state/guest_list_controller.dart';
import 'package:gate_monitor/state/providers.dart';
import 'package:gate_monitor/widgets/guest_entry_form.dart';
import 'package:gate_monitor/widgets/history_dialog.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// End-to-end integration test using SQLite (real storage).
void main() {
  setUpAll(() {
    // Initialize FFI for testing
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });
  testWidgets('E2E with SQLite: Full user flow', (WidgetTester tester) async {
    // Create SQLite repository
    final sqliteRepository = SqliteGuestRepository();

    // Clean database
    final db = await sqliteRepository.database;
    await db.delete('guest_entries');

    final container = ProviderContainer(
      overrides: [
        useRealStorageProvider.overrideWith((ref) => true),
        guestRepositoryProvider.overrideWith((ref) => sqliteRepository),
      ],
    );

    // Build the app
    await tester.pumpWidget(
      ProviderScope(
        parent: container,
        child: const MaterialApp(
          home: MainScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Step 1: Add a guest
    await tester.enterText(find.byType(TextFormField).at(0), 'John Doe');
    await tester.enterText(find.byType(TextFormField).at(1), 'A101');
    await tester.enterText(find.byType(TextFormField).at(2), '2');
    await tester.tap(find.text('Add Guest'));
    await tester.pumpAndSettle();

    // Verify guest was added
    expect(find.text('John Doe'), findsOneWidget);
    expect(find.text('A101 • 2 people'), findsOneWidget);

    // Verify default status is beach (switch should be ON)
    final switchWidget = tester.widget<Switch>(find.byType(Switch));
    expect(switchWidget.value, isTrue);

    // Step 2: Toggle status
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    // Verify status changed to condo (switch should be OFF)
    final switchWidget2 = tester.widget<Switch>(find.byType(Switch));
    expect(switchWidget2.value, isFalse);

    // Verify status is still only beach or condo
    final entries = await sqliteRepository.getTodayEntriesSorted(DateTime.now().toUtc());
    expect(entries.length, 1);
    expect(
      entries[0].status == GuestStatus.beach || entries[0].status == GuestStatus.condo,
      isTrue,
    );

    // Step 3: Open history dialog
    await tester.tap(find.byIcon(Icons.history));
    await tester.pumpAndSettle();

    expect(find.byType(HistoryDialog), findsOneWidget);
    expect(find.text('John Doe'), findsWidgets); // Should appear in history

    // Close history dialog
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    // Step 4: Verify status safety throughout
    final allEntries = await sqliteRepository.getAllEntriesSorted();
    for (final entry in allEntries) {
      expect(
        entry.status == GuestStatus.beach || entry.status == GuestStatus.condo,
        isTrue,
        reason: 'Entry ${entry.id} has invalid status: ${entry.status}',
      );
    }

    // Cleanup
    await sqliteRepository.close();
    container.dispose();
  });

  testWidgets('E2E with SQLite: Multiple guests and status toggles', (WidgetTester tester) async {
    final sqliteRepository = SqliteGuestRepository();

    // Clean database
    final db = await sqliteRepository.database;
    await db.delete('guest_entries');

    final container = ProviderContainer(
      overrides: [
        useRealStorageProvider.overrideWith((ref) => true),
        guestRepositoryProvider.overrideWith((ref) => sqliteRepository),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        parent: container,
        child: const MaterialApp(
          home: MainScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Add multiple guests
    await tester.enterText(find.byType(TextFormField).at(0), 'Guest 1');
    await tester.enterText(find.byType(TextFormField).at(1), 'A101');
    await tester.enterText(find.byType(TextFormField).at(2), '1');
    await tester.tap(find.text('Add Guest'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'Guest 2');
    await tester.enterText(find.byType(TextFormField).at(1), 'B202');
    await tester.enterText(find.byType(TextFormField).at(2), '2');
    await tester.tap(find.text('Add Guest'));
    await tester.pumpAndSettle();

    // Verify both guests are displayed
    expect(find.text('Guest 1'), findsOneWidget);
    expect(find.text('Guest 2'), findsOneWidget);

    // Toggle statuses multiple times
    final switches = find.byType(Switch);
    expect(switches, findsNWidgets(2));

    // Toggle first switch
    await tester.tap(switches.at(0));
    await tester.pumpAndSettle();

    // Toggle second switch
    await tester.tap(switches.at(1));
    await tester.pumpAndSettle();

    // Verify all statuses are still valid
    final entries = await sqliteRepository.getTodayEntriesSorted(DateTime.now().toUtc());

    expect(entries.length, 2);
    for (final entry in entries) {
      expect(
        entry.status == GuestStatus.beach || entry.status == GuestStatus.condo,
        isTrue,
      );
    }

    // Cleanup
    await sqliteRepository.close();
    container.dispose();
  });

  testWidgets('E2E with SQLite: Data persistence', (WidgetTester tester) async {
    final sqliteRepository = SqliteGuestRepository();

    // Clean database
    final db = await sqliteRepository.database;
    await db.delete('guest_entries');

    // Add entry directly to database
    await sqliteRepository.insertEntry(
      GuestEntry(
        guestName: 'Persisted Guest',
        apartment: 'C303',
        personCount: 3,
        status: GuestStatus.beach,
        timestamp: DateTime.now(),
      ),
    );

    // Create new container and verify data persists
    final container = ProviderContainer(
      overrides: [
        useRealStorageProvider.overrideWith((ref) => true),
        guestRepositoryProvider.overrideWith((ref) => sqliteRepository),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        parent: container,
        child: const MaterialApp(
          home: MainScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify persisted entry appears
    expect(find.text('Persisted Guest'), findsOneWidget);
    expect(find.text('C303 • 3 people'), findsOneWidget);

    // Cleanup
    await sqliteRepository.close();
    container.dispose();
  });
}

