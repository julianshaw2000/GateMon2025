/// Abstract service for managing application settings.
abstract class SettingsService {
  /// Saves the gate URL.
  Future<void> saveGateUrl(String url);

  /// Loads the gate URL. Always returns a non-empty string.
  /// Returns default URL if none is saved.
  Future<String> loadGateUrl();
}


