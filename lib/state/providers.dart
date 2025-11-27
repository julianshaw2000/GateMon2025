import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/guest_repository.dart';
import '../data/mock_guest_repository.dart';
import '../data/sqlite_guest_repository.dart';
import '../services/cleanup_service.dart';
import '../services/gate_http_service.dart';
import '../services/http_gate_http_service.dart';
import '../services/mock_cleanup_service.dart';
import '../services/mock_gate_http_service.dart';
import '../services/mock_settings_service.dart';
import '../services/prefs_settings_service.dart';
import '../services/settings_service.dart';

/// Flag to control whether to use real implementations or mocks.
/// Set to true to use SQLite, SharedPreferences, and HTTP.
/// Set to false to use mocks (for testing only).
final useRealStorageProvider = Provider<bool>((ref) {
  // Use real storage by default in production
  return true; // Default to real storage (SQLite, SharedPreferences, HTTP)
});

/// Provider for GuestRepository.
/// Uses SQLite if useRealStorageProvider is true, otherwise uses mocks.
final guestRepositoryProvider = Provider<GuestRepository>((ref) {
  final useReal = ref.watch(useRealStorageProvider);
  if (useReal) {
    return SqliteGuestRepository();
  } else {
    return MockGuestRepository();
  }
});

/// Provider for SettingsService.
/// Uses SharedPreferences if useRealStorageProvider is true, otherwise uses mocks.
final settingsServiceProvider = Provider<SettingsService>((ref) {
  final useReal = ref.watch(useRealStorageProvider);
  if (useReal) {
    return PrefsSettingsService();
  } else {
    return MockSettingsService();
  }
});

/// Provider for GateHttpService.
/// Uses HTTP if useRealStorageProvider is true, otherwise uses mocks.
final gateHttpServiceProvider = Provider<GateHttpService>((ref) {
  final settingsService = ref.watch(settingsServiceProvider);
  final useReal = ref.watch(useRealStorageProvider);
  if (useReal) {
    return HttpGateHttpService(settingsService);
  } else {
    return MockGateHttpService(settingsService);
  }
});

/// Provider for CleanupService (uses repository from guestRepositoryProvider).
final cleanupServiceProvider = Provider<CleanupService>((ref) {
  final repository = ref.watch(guestRepositoryProvider);
  return MockCleanupService(repository);
});

