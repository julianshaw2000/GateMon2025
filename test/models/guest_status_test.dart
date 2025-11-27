import 'package:flutter_test/flutter_test.dart';
import 'package:gate_monitor/models/guest_status.dart';

void main() {
  group('GuestStatusUtils.fromRaw', () {
    test('maps "IN" to beach', () {
      expect(GuestStatusUtils.fromRaw('IN'), GuestStatus.beach);
    });

    test('maps "BEACH" to beach', () {
      expect(GuestStatusUtils.fromRaw('BEACH'), GuestStatus.beach);
    });

    test('maps "ENTER" to beach', () {
      expect(GuestStatusUtils.fromRaw('ENTER'), GuestStatus.beach);
    });

    test('maps "OUT" to condo', () {
      expect(GuestStatusUtils.fromRaw('OUT'), GuestStatus.condo);
    });

    test('maps "CONDO" to condo', () {
      expect(GuestStatusUtils.fromRaw('CONDO'), GuestStatus.condo);
    });

    test('maps "EXIT" to condo', () {
      expect(GuestStatusUtils.fromRaw('EXIT'), GuestStatus.condo);
    });

    test('maps null to beach (default)', () {
      expect(GuestStatusUtils.fromRaw(null), GuestStatus.beach);
    });

    test('maps empty string to beach (default)', () {
      expect(GuestStatusUtils.fromRaw(''), GuestStatus.beach);
    });

    test('maps invalid string to beach (default)', () {
      expect(GuestStatusUtils.fromRaw('invalid'), GuestStatus.beach);
    });

    test('maps lowercase "beach" to beach', () {
      expect(GuestStatusUtils.fromRaw('beach'), GuestStatus.beach);
    });

    test('maps lowercase "condo" to condo', () {
      expect(GuestStatusUtils.fromRaw('condo'), GuestStatus.condo);
    });

    test('maps whitespace-trimmed values correctly', () {
      expect(GuestStatusUtils.fromRaw('  BEACH  '), GuestStatus.beach);
      expect(GuestStatusUtils.fromRaw('  CONDO  '), GuestStatus.condo);
    });

    test('NEVER returns any status other than beach or condo', () {
      // Test various edge cases
      final testCases = [
        null,
        '',
        'invalid',
        'UNKNOWN',
        '123',
        'beach_condo',
        'BEACHCONDO',
      ];

      for (final testCase in testCases) {
        final result = GuestStatusUtils.fromRaw(testCase);
        expect(
          result == GuestStatus.beach || result == GuestStatus.condo,
          isTrue,
          reason: 'fromRaw("$testCase") returned $result, which is not beach or condo',
        );
      }
    });
  });

  group('GuestStatusUtils.toRaw', () {
    test('converts beach to "BEACH"', () {
      expect(GuestStatusUtils.toRaw(GuestStatus.beach), 'BEACH');
    });

    test('converts condo to "CONDO"', () {
      expect(GuestStatusUtils.toRaw(GuestStatus.condo), 'CONDO');
    });

    test('always returns uppercase string', () {
      expect(GuestStatusUtils.toRaw(GuestStatus.beach), 'BEACH');
      expect(GuestStatusUtils.toRaw(GuestStatus.condo), 'CONDO');
    });
  });
}


