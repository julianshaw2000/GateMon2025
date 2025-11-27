import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gate_monitor/data/mock_guest_repository.dart';
import 'package:gate_monitor/models/guest_entry.dart';
import 'package:gate_monitor/models/guest_status.dart';
import 'package:gate_monitor/state/providers.dart';
import 'package:gate_monitor/widgets/history_dialog.dart';

void main() {
  testWidgets('HistoryDialog shows loading state', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: HistoryDialog(),
          ),
        ),
      ),
    );

    // Initially loading
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('HistoryDialog shows empty state', (WidgetTester tester) async {
    final container = ProviderContainer();

    await tester.pumpWidget(
      ProviderScope(
        parent: container,
        child: const MaterialApp(
          home: Scaffold(
            body: HistoryDialog(),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('No entries found'), findsOneWidget);

    container.dispose();
  });

  testWidgets('HistoryDialog shows entries sorted by date descending', (WidgetTester tester) async {
    final container = ProviderContainer();
    final repository = container.read(guestRepositoryProvider) as MockGuestRepository;

    // Add entries with different timestamps
    await repository.insertEntry(GuestEntry(
      guestName: 'Old Guest',
      apartment: 'A101',
      personCount: 1,
      status: GuestStatus.beach,
      timestamp: DateTime(2024, 1, 1, 10, 0),
    ));

    await repository.insertEntry(GuestEntry(
      guestName: 'New Guest',
      apartment: 'B202',
      personCount: 2,
      status: GuestStatus.condo,
      timestamp: DateTime(2024, 1, 2, 12, 0),
    ));

    await tester.pumpWidget(
      ProviderScope(
        parent: container,
        child: const MaterialApp(
          home: Scaffold(
            body: HistoryDialog(),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Should show entries, newest first
    expect(find.text('New Guest'), findsOneWidget);
    expect(find.text('Old Guest'), findsOneWidget);

    // Verify order (newest first)
    final listTiles = find.byType(ListTile);
    expect(listTiles, findsNWidgets(2));

    final firstTile = tester.widget<ListTile>(listTiles.first);
    final firstTitle = firstTile.title as Text;
    expect(firstTitle.data, 'New Guest');

    container.dispose();
  });

  testWidgets('HistoryDialog shows status badges', (WidgetTester tester) async {
    final container = ProviderContainer();
    final repository = container.read(guestRepositoryProvider) as MockGuestRepository;

    await repository.insertEntry(GuestEntry(
      guestName: 'Beach Guest',
      apartment: 'A101',
      personCount: 1,
      status: GuestStatus.beach,
      timestamp: DateTime.now(),
    ));

    await repository.insertEntry(GuestEntry(
      guestName: 'Condo Guest',
      apartment: 'B202',
      personCount: 1,
      status: GuestStatus.condo,
      timestamp: DateTime.now(),
    ));

    await tester.pumpWidget(
      ProviderScope(
        parent: container,
        child: const MaterialApp(
          home: Scaffold(
            body: HistoryDialog(),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Should show status badges
    expect(find.text('BEACH'), findsOneWidget);
    expect(find.text('CONDO'), findsOneWidget);
  });

  testWidgets('HistoryDialog maintains status safety - only beach or condo', (WidgetTester tester) async {
    final container = ProviderContainer();
    final repository = container.read(guestRepositoryProvider) as MockGuestRepository;

    await repository.insertEntry(GuestEntry(
      guestName: 'Guest 1',
      apartment: 'A101',
      personCount: 1,
      status: GuestStatus.beach,
      timestamp: DateTime.now(),
    ));

    await repository.insertEntry(GuestEntry(
      guestName: 'Guest 2',
      apartment: 'B202',
      personCount: 1,
      status: GuestStatus.condo,
      timestamp: DateTime.now(),
    ));

    await tester.pumpWidget(
      ProviderScope(
        parent: container,
        child: const MaterialApp(
          home: Scaffold(
            body: HistoryDialog(),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify only BEACH and CONDO badges exist
    final badges = find.byType(Chip);
    expect(badges, findsNWidgets(2));

    // Check each badge
    final badge1 = tester.widget<Chip>(badges.at(0));
    final badge2 = tester.widget<Chip>(badges.at(1));

    final label1 = badge1.label as Text;
    final label2 = badge2.label as Text;

    expect(
      label1.data == 'BEACH' || label1.data == 'CONDO',
      isTrue,
      reason: 'Found invalid status badge: ${label1.data}',
    );
    expect(
      label2.data == 'BEACH' || label2.data == 'CONDO',
      isTrue,
      reason: 'Found invalid status badge: ${label2.data}',
    );

    container.dispose();
  });
}

