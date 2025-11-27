import 'package:flutter_test/flutter_test.dart';
import 'package:gate_monitor/models/guest_entry.dart';
import 'package:gate_monitor/models/guest_status.dart';

void main() {
  group('GuestEntry', () {
    test('creates entry with all fields', () {
      final timestamp = DateTime.now();
      final entry = GuestEntry(
        id: 1,
        guestName: 'John Doe',
        apartment: 'A101',
        personCount: 2,
        status: GuestStatus.beach,
        timestamp: timestamp,
      );

      expect(entry.id, 1);
      expect(entry.guestName, 'John Doe');
      expect(entry.apartment, 'A101');
      expect(entry.personCount, 2);
      expect(entry.status, GuestStatus.beach);
      expect(entry.timestamp, timestamp);
    });

    test('creates entry without id', () {
      final timestamp = DateTime.now();
      final entry = GuestEntry(
        guestName: 'Jane Doe',
        apartment: 'B202',
        personCount: 1,
        status: GuestStatus.condo,
        timestamp: timestamp,
      );

      expect(entry.id, isNull);
      expect(entry.guestName, 'Jane Doe');
      expect(entry.status, GuestStatus.condo);
    });
  });

  group('GuestEntry.fromMap', () {
    test('creates entry from map with normalized status', () {
      final map = {
        'id': 1,
        'guestName': 'John Doe',
        'apartment': 'A101',
        'personCount': 2,
        'status': 'IN', // Should normalize to beach
        'timestamp': '2024-01-01T12:00:00.000Z',
      };

      final entry = GuestEntry.fromMap(map);

      expect(entry.id, 1);
      expect(entry.guestName, 'John Doe');
      expect(entry.status, GuestStatus.beach); // Normalized
    });

    test('normalizes "OUT" to condo', () {
      final map = {
        'guestName': 'Jane Doe',
        'apartment': 'B202',
        'personCount': 1,
        'status': 'OUT',
        'timestamp': '2024-01-01T12:00:00.000Z',
      };

      final entry = GuestEntry.fromMap(map);
      expect(entry.status, GuestStatus.condo);
    });

    test('normalizes null status to beach', () {
      final map = {
        'guestName': 'Test',
        'apartment': 'C303',
        'personCount': 1,
        'status': null,
        'timestamp': '2024-01-01T12:00:00.000Z',
      };

      final entry = GuestEntry.fromMap(map);
      expect(entry.status, GuestStatus.beach);
    });

    test('normalizes invalid status to beach', () {
      final map = {
        'guestName': 'Test',
        'apartment': 'C303',
        'personCount': 1,
        'status': 'INVALID',
        'timestamp': '2024-01-01T12:00:00.000Z',
      };

      final entry = GuestEntry.fromMap(map);
      expect(entry.status, GuestStatus.beach);
    });

    test('NEVER creates entry with status other than beach or condo', () {
      final testCases = [
        null,
        '',
        'invalid',
        'UNKNOWN',
      ];

      for (final statusValue in testCases) {
        final map = {
          'guestName': 'Test',
          'apartment': 'A101',
          'personCount': 1,
          'status': statusValue,
          'timestamp': '2024-01-01T12:00:00.000Z',
        };

        final entry = GuestEntry.fromMap(map);
        expect(
          entry.status == GuestStatus.beach || entry.status == GuestStatus.condo,
          isTrue,
          reason: 'fromMap with status="$statusValue" produced invalid status: ${entry.status}',
        );
      }
    });
  });

  group('GuestEntry.toMap', () {
    test('converts entry to map with raw status', () {
      final timestamp = DateTime(2024, 1, 1, 12, 0, 0);
      final entry = GuestEntry(
        id: 1,
        guestName: 'John Doe',
        apartment: 'A101',
        personCount: 2,
        status: GuestStatus.beach,
        timestamp: timestamp,
      );

      final map = entry.toMap();

      expect(map['id'], 1);
      expect(map['guestName'], 'John Doe');
      expect(map['apartment'], 'A101');
      expect(map['personCount'], 2);
      expect(map['status'], 'BEACH'); // Raw format
      expect(map['timestamp'], timestamp.toIso8601String());
    });

    test('converts condo status to "CONDO"', () {
      final entry = GuestEntry(
        guestName: 'Jane Doe',
        apartment: 'B202',
        personCount: 1,
        status: GuestStatus.condo,
        timestamp: DateTime.now(),
      );

      final map = entry.toMap();
      expect(map['status'], 'CONDO');
    });

    test('omits id when null', () {
      final entry = GuestEntry(
        guestName: 'Test',
        apartment: 'C303',
        personCount: 1,
        status: GuestStatus.beach,
        timestamp: DateTime.now(),
      );

      final map = entry.toMap();
      expect(map.containsKey('id'), isFalse);
    });

    test('always produces "BEACH" or "CONDO" in status field', () {
      final beachEntry = GuestEntry(
        guestName: 'Test',
        apartment: 'A101',
        personCount: 1,
        status: GuestStatus.beach,
        timestamp: DateTime.now(),
      );

      final condoEntry = GuestEntry(
        guestName: 'Test',
        apartment: 'A101',
        personCount: 1,
        status: GuestStatus.condo,
        timestamp: DateTime.now(),
      );

      expect(beachEntry.toMap()['status'], 'BEACH');
      expect(condoEntry.toMap()['status'], 'CONDO');
    });
  });

  group('GuestEntry.copyWith', () {
    test('creates copy with updated fields', () {
      final original = GuestEntry(
        id: 1,
        guestName: 'John Doe',
        apartment: 'A101',
        personCount: 2,
        status: GuestStatus.beach,
        timestamp: DateTime(2024, 1, 1),
      );

      final updated = original.copyWith(
        guestName: 'Jane Doe',
        status: GuestStatus.condo,
      );

      expect(updated.id, 1);
      expect(updated.guestName, 'Jane Doe');
      expect(updated.apartment, 'A101');
      expect(updated.personCount, 2);
      expect(updated.status, GuestStatus.condo);
      expect(updated.timestamp, DateTime(2024, 1, 1));
    });

    test('preserves original when no fields updated', () {
      final original = GuestEntry(
        guestName: 'John Doe',
        apartment: 'A101',
        personCount: 2,
        status: GuestStatus.beach,
        timestamp: DateTime(2024, 1, 1),
      );

      final copy = original.copyWith();

      expect(copy.guestName, original.guestName);
      expect(copy.apartment, original.apartment);
      expect(copy.personCount, original.personCount);
      expect(copy.status, original.status);
      expect(copy.timestamp, original.timestamp);
    });
  });
}


