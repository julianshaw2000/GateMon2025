import 'package:flutter_test/flutter_test.dart';
import 'package:gate_monitor/data/sqlite_guest_repository.dart';
import 'package:gate_monitor/models/guest_entry.dart';
import 'package:gate_monitor/models/guest_status.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late SqliteGuestRepository repository;

  setUpAll(() {
    // Initialize FFI for testing
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    repository = SqliteGuestRepository();
    // Clean up any existing data
    final db = await repository.database;
    await db.delete('guest_entries');
  });

  tearDown(() async {
    await repository.close();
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
      expect(id, greaterThan(0));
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

    test('maintains status safety - only beach or condo', () async {
      await repository.insertEntry(GuestEntry(
        guestName: 'Test',
        apartment: 'A101',
        personCount: 1,
        status: GuestStatus.beach,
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
      final updated = entries.firstWhere((e) => e.id == id);
      expect(updated.status, GuestStatus.condo);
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

