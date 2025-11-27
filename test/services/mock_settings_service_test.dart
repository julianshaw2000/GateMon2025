import 'package:flutter_test/flutter_test.dart';
import 'package:gate_monitor/services/mock_settings_service.dart';

void main() {
  late MockSettingsService service;

  setUp(() {
    service = MockSettingsService();
  });

  group('loadGateUrl', () {
    test('returns default URL when none saved', () async {
      final url = await service.loadGateUrl();
      expect(url, 'http://192.168.0.40/relay/0?turn=on&timer=5');
    });

    test('returns saved URL after save', () async {
      const customUrl = 'http://192.168.1.100/relay/0?turn=on&timer=5';
      await service.saveGateUrl(customUrl);

      final url = await service.loadGateUrl();
      expect(url, customUrl);
    });

    test('always returns non-empty string', () async {
      final url = await service.loadGateUrl();
      expect(url.isNotEmpty, isTrue);
    });
  });

  group('saveGateUrl', () {
    test('saves URL correctly', () async {
      const customUrl = 'http://example.com/gate';
      await service.saveGateUrl(customUrl);

      final loaded = await service.loadGateUrl();
      expect(loaded, customUrl);
    });

    test('overwrites previous URL', () async {
      await service.saveGateUrl('http://first.com');
      await service.saveGateUrl('http://second.com');

      final url = await service.loadGateUrl();
      expect(url, 'http://second.com');
    });
  });
}


