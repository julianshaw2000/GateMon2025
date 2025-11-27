import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gate_monitor/models/guest_entry.dart';
import 'package:gate_monitor/models/guest_status.dart';
import 'package:gate_monitor/state/guest_list_controller.dart';
import 'package:gate_monitor/widgets/guest_list_view.dart';

void main() {
  testWidgets('GuestListView shows loading state', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: GuestListView(),
          ),
        ),
      ),
    );

    // Initially loading
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('GuestListView shows empty state', (WidgetTester tester) async {
    final container = ProviderContainer();

    // Wait for initial load
    await container.read(guestListControllerProvider.future);

    await tester.pumpWidget(
      ProviderScope(
        parent: container,
        child: const MaterialApp(
          home: Scaffold(
            body: GuestListView(),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('No guests today'), findsOneWidget);

    container.dispose();
  });

  testWidgets('GuestListView shows entries', (WidgetTester tester) async {
    final container = ProviderContainer();
    final controller = container.read(guestListControllerProvider.notifier);

    // Wait for initial load
    await container.read(guestListControllerProvider.future);

    // Add an entry
    await controller.addGuest(
      guestName: 'John Doe',
      apartment: 'A101',
      personCount: 2,
    );

    await tester.pumpWidget(
      ProviderScope(
        parent: container,
        child: const MaterialApp(
          home: Scaffold(
            body: GuestListView(),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('John Doe'), findsOneWidget);
    expect(find.text('A101 • 2 people'), findsOneWidget);

    container.dispose();
  });
}


