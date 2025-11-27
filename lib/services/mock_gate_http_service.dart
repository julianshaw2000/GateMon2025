import 'gate_http_service.dart';
import 'settings_service.dart';

/// In-memory mock implementation of GateHttpService.
class MockGateHttpService implements GateHttpService {
  final SettingsService _settingsService;

  MockGateHttpService(this._settingsService);

  @override
  Future<GateHttpResult> openGate() async {
    final url = await _settingsService.loadGateUrl();
    if (url.isEmpty) {
      return const GateHttpResult(
        success: false,
        error: 'Gate URL is not configured',
      );
    }
    // Mock always returns success
    return const GateHttpResult(success: true);
  }
}


