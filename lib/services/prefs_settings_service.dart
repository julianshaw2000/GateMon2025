import 'package:shared_preferences/shared_preferences.dart';
import 'settings_service.dart';

/// SharedPreferences implementation of SettingsService.
class PrefsSettingsService implements SettingsService {
  static const String _gateUrlKey = 'gate_url';
  static const String _defaultGateUrl =
      'http://192.168.0.40/relay/0?turn=on&timer=5';

  @override
  Future<void> saveGateUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_gateUrlKey, url);
  }

  @override
  Future<String> loadGateUrl() async {
    final prefs = await SharedPreferences.getInstance();
    final url = prefs.getString(_gateUrlKey);
    return url ?? _defaultGateUrl;
  }
}


