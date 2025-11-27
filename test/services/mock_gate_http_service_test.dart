import 'package:flutter_test/flutter_test.dart';
import 'package:gate_monitor/services/mock_gate_http_service.dart';
import 'package:gate_monitor/services/mock_settings_service.dart';

void main() {
  late MockSettingsService settingsService;
  late MockGateHttpService httpService;

  setUp(() {
    settingsService = MockSettingsService();
    httpService = MockGateHttpService(settingsService);
  });

  group('openGate', () {
    test('returns success when URL is configured', () async {
      await settingsService.saveGateUrl('http://example.com/gate');

      final result = await httpService.openGate();

      expect(result.success, isTrue);
      expect(result.error, isNull);
    });

    test('returns success with default URL', () async {
      // Don't save URL, should use default
      final result = await httpService.openGate();

      expect(result.success, isTrue);
      expect(result.error, isNull);
    });

    test('returns error when URL is empty', () async {
      // Create a service with empty URL (edge case)
      await settingsService.saveGateUrl('');

      final result = await httpService.openGate();

      expect(result.success, isFalse);
      expect(result.error, 'Gate URL is not configured');
    });
  });
}


