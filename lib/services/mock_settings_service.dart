import 'settings_service.dart';

/// In-memory mock implementation of SettingsService.
class MockSettingsService implements SettingsService {
  static const String _defaultGateUrl =
      'http://192.168.0.40/relay/0?turn=on&timer=5';

  String? _gateUrl;

  @override
  Future<void> saveGateUrl(String url) async {
    _gateUrl = url;
  }

  @override
  Future<String> loadGateUrl() async {
    return _gateUrl ?? _defaultGateUrl;
  }
}


