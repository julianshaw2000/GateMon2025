import 'package:flutter_test/flutter_test.dart';
import 'package:gate_monitor/data/mock_guest_repository.dart';
import 'package:gate_monitor/models/guest_entry.dart';
import 'package:gate_monitor/models/guest_status.dart';

void main() {
  late MockGuestRepository repository;

  setUp(() {
    repository = MockGuestRepository();
  });

  group('insertEntry', () {
    test('inserts entry and returns ID', () async {
      final entry = GuestEntry(
        guestName: 'John Doe',
        apartment: 'A101',
        personCount: 2,
        status: GuestStatus.beach,
        timestamp: DateTime.now(),
      );

      final id = await repository.insertEntry(entry);
      expect(id, 1);
    });

    test('assigns sequential IDs', () async {
      final entry1 = GuestEntry(
        guestName: 'John',
        apartment: 'A101',
        personCount: 1,
        status: GuestStatus.beach,
        timestamp: DateTime.now(),
      );
      final entry2 = GuestEntry(
        guestName: 'Jane',
        apartment: 'B202',
        personCount: 1,
        status: GuestStatus.condo,
        timestamp: DateTime.now(),
      );

      final id1 = await repository.insertEntry(entry1);
      final id2 = await repository.insertEntry(entry2);

      expect(id1, 1);
      expect(id2, 2);
    });
  });

  group('getAllEntriesSorted', () {
    test('sorts BEACH first, then CONDO', () async {
      final now = DateTime.now();
      await repository.insertEntry(GuestEntry(
        guestName: 'Condo Guest',
        apartment: 'C303',
        personCount: 1,
        status: GuestStatus.condo,
        timestamp: now,
      ));
      await repository.insertEntry(GuestEntry(
        guestName: 'Beach Guest',
        apartment: 'A101',
        personCount: 1,
        status: GuestStatus.beach,
        timestamp: now.add(const Duration(minutes: 1)),
      ));

      final entries = await repository.getAllEntriesSorted();

      expect(entries.length, 2);
      expect(entries[0].status, GuestStatus.beach);
      expect(entries[1].status, GuestStatus.condo);
    });

    test('sorts by timestamp DESC within status groups', () async {
      final now = DateTime.now();
      await repository.insertEntry(GuestEntry(
        guestName: 'Beach 1',
        apartment: 'A101',
        personCount: 1,
        status: GuestStatus.beach,
        timestamp: now,
      ));
      await repository.insertEntry(GuestEntry(
        guestName: 'Beach 2',
        apartment: 'A102',
        personCount: 1,
        status: GuestStatus.beach,
        timestamp: now.add(const Duration(minutes: 1)),
      ));

      final entries = await repository.getAllEntriesSorted();

      expect(entries.length, 2);
      expect(entries[0].guestName, 'Beach 2'); // More recent first
      expect(entries[1].guestName, 'Beach 1');
    });

    test('maintains status safety - only beach or condo', () async {
      await repository.insertEntry(GuestEntry(
        guestName: 'Test',
        apartment: 'A101',
        personCount: 1,
        status: GuestStatus.beach,
        timestamp: DateTime.now(),
      ));
      await repository.insertEntry(GuestEntry(
        guestName: 'Test2',
        apartment: 'B202',
        personCount: 1,
        status: GuestStatus.condo,
        timestamp: DateTime.now(),
      ));

      final entries = await repository.getAllEntriesSorted();

      for (final entry in entries) {
        expect(
          entry.status == GuestStatus.beach || entry.status == GuestStatus.condo,
          isTrue,
        );
      }
    });
  });

  group('getTodayEntriesSorted', () {
    test('returns only today entries (UTC)', () async {
      final nowUtc = DateTime.utc(2024, 1, 15, 12, 0);
      final yesterday = DateTime.utc(2024, 1, 14, 12, 0);
      final today = DateTime.utc(2024, 1, 15, 10, 0);

      await repository.insertEntry(GuestEntry(
        guestName: 'Yesterday',
        apartment: 'A101',
        personCount: 1,
        status: GuestStatus.beach,
        timestamp: yesterday,
      ));
      await repository.insertEntry(GuestEntry(
        guestName: 'Today',
        apartment: 'B202',
        personCount: 1,
        status: GuestStatus.beach,
        timestamp: today,
      ));

      final entries = await repository.getTodayEntriesSorted(nowUtc);

      expect(entries.length, 1);
      expect(entries[0].guestName, 'Today');
    });

    test('sorts today entries correctly', () async {
      final nowUtc = DateTime.utc(2024, 1, 15, 12, 0);
      final today1 = DateTime.utc(2024, 1, 15, 10, 0);
      final today2 = DateTime.utc(2024, 1, 15, 11, 0);

      await repository.insertEntry(GuestEntry(
        guestName: 'Beach',
        apartment: 'A101',
        personCount: 1,
        status: GuestStatus.beach,
        timestamp: today1,
      ));
      await repository.insertEntry(GuestEntry(
        guestName: 'Condo',
        apartment: 'B202',
        personCount: 1,
        status: GuestStatus.condo,
        timestamp: today2,
      ));

      final entries = await repository.getTodayEntriesSorted(nowUtc);

      expect(entries.length, 2);
      expect(entries[0].status, GuestStatus.beach);
      expect(entries[1].status, GuestStatus.condo);
    });
  });

  group('getAllEntriesByDateDescending', () {
    test('sorts by timestamp descending', () async {
      final now = DateTime.now();
      await repository.insertEntry(GuestEntry(
        guestName: 'Old',
        apartment: 'A101',
        personCount: 1,
        status: GuestStatus.beach,
        timestamp: now,
      ));
      await repository.insertEntry(GuestEntry(
        guestName: 'New',
        apartment: 'B202',
        personCount: 1,
        status: GuestStatus.beach,
        timestamp: now.add(const Duration(hours: 1)),
      ));

      final entries = await repository.getAllEntriesByDateDescending();

      expect(entries.length, 2);
      expect(entries[0].guestName, 'New');
      expect(entries[1].guestName, 'Old');
    });
  });

  group('updateStatus', () {
    test('updates status of existing entry', () async {
      final entry = GuestEntry(
        guestName: 'John',
        apartment: 'A101',
        personCount: 1,
        status: GuestStatus.beach,
        timestamp: DateTime.now(),
      );

      final id = await repository.insertEntry(entry);
      await repository.updateStatus(id, GuestStatus.condo);

      final entries = await repository.getAllEntriesSorted();
      expect(entries[0].status, GuestStatus.condo);
    });

    test('maintains status safety after update', () async {
      final entry = GuestEntry(
        guestName: 'John',
        apartment: 'A101',
        personCount: 1,
        status: GuestStatus.beach,
        timestamp: DateTime.now(),
      );

      final id = await repository.insertEntry(entry);
      await repository.updateStatus(id, GuestStatus.condo);

      final entries = await repository.getAllEntriesSorted();
      final updated = entries.firstWhere((e) => e.id == id);
      expect(
        updated.status == GuestStatus.beach || updated.status == GuestStatus.condo,
        isTrue,
      );
    });
  });

  group('cleanupOldEntries', () {
    test('removes entries older than 3 months', () async {
      final nowUtc = DateTime.utc(2024, 4, 1);
      final oldDate = DateTime.utc(2024, 1, 1); // 3 months ago
      final recentDate = DateTime.utc(2024, 3, 15); // Less than 3 months ago

      await repository.insertEntry(GuestEntry(
        guestName: 'Old',
        apartment: 'A101',
        personCount: 1,
        status: GuestStatus.beach,
        timestamp: oldDate,
      ));
      await repository.insertEntry(GuestEntry(
        guestName: 'Recent',
        apartment: 'B202',
        personCount: 1,
        status: GuestStatus.beach,
        timestamp: recentDate,
      ));

      await repository.cleanupOldEntries(nowUtc);

      final entries = await repository.getAllEntriesSorted();
      expect(entries.length, 1);
      expect(entries[0].guestName, 'Recent');
    });
  });
}


