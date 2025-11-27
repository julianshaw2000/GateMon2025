import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gate_monitor/data/mock_guest_repository.dart';
import 'package:gate_monitor/models/guest_status.dart';
import 'package:gate_monitor/screens/main_screen.dart';
import 'package:gate_monitor/services/mock_gate_http_service.dart';
import 'package:gate_monitor/services/mock_settings_service.dart';
import 'package:gate_monitor/state/guest_list_controller.dart';
import 'package:gate_monitor/state/providers.dart';
import 'package:gate_monitor/widgets/guest_entry_form.dart';
import 'package:gate_monitor/widgets/history_dialog.dart';
import 'package:gate_monitor/widgets/settings_dialog.dart';

/// End-to-end integration test simulating the full user flow.
void main() {
  testWidgets('E2E: Full user flow with mocks', (WidgetTester tester) async {
    final container = ProviderContainer();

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
    final repository = container.read(guestRepositoryProvider) as MockGuestRepository;
    final entries = await repository.getTodayEntriesSorted(DateTime.now().toUtc());
    expect(entries.length, 1);
    expect(
      entries[0].status == GuestStatus.beach || entries[0].status == GuestStatus.condo,
      isTrue,
    );

    // Step 3: Open gate (using default settings)
    await tester.tap(find.byIcon(Icons.lock_open));
    await tester.pumpAndSettle();

    // Verify success message
    expect(find.text('Gate opened successfully'), findsOneWidget);

    // Step 4: Open history dialog
    await tester.tap(find.byIcon(Icons.history));
    await tester.pumpAndSettle();

    expect(find.byType(HistoryDialog), findsOneWidget);
    expect(find.text('John Doe'), findsWidgets); // Should appear in history

    // Close history dialog
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    // Step 5: Verify status safety throughout
    final allEntries = await repository.getAllEntriesSorted();
    for (final entry in allEntries) {
      expect(
        entry.status == GuestStatus.beach || entry.status == GuestStatus.condo,
        isTrue,
        reason: 'Entry ${entry.id} has invalid status: ${entry.status}',
      );
    }

    container.dispose();
  });

  testWidgets('E2E: Settings service functionality', (WidgetTester tester) async {
    final container = ProviderContainer();
    final settingsService = container.read(settingsServiceProvider) as MockSettingsService;

    // Test settings service directly
    await settingsService.saveGateUrl('http://custom.com/gate');
    final savedUrl = await settingsService.loadGateUrl();
    expect(savedUrl, 'http://custom.com/gate');

    // Reset to default
    await settingsService.saveGateUrl('http://192.168.0.40/relay/0?turn=on&timer=5');
    final defaultUrl = await settingsService.loadGateUrl();
    expect(defaultUrl, 'http://192.168.0.40/relay/0?turn=on&timer=5');

    container.dispose();
  });

  testWidgets('E2E: Multiple guests and status toggles', (WidgetTester tester) async {
    final container = ProviderContainer();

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
    final repository = container.read(guestRepositoryProvider) as MockGuestRepository;
    final entries = await repository.getTodayEntriesSorted(DateTime.now().toUtc());

    expect(entries.length, 2);
    for (final entry in entries) {
      expect(
        entry.status == GuestStatus.beach || entry.status == GuestStatus.condo,
        isTrue,
      );
    }

    container.dispose();
  });
}

