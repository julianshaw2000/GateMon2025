import '../data/guest_repository.dart';
import 'cleanup_service.dart';

/// In-memory mock implementation of CleanupService.
class MockCleanupService implements CleanupService {
  final GuestRepository _repository;

  MockCleanupService(this._repository);

  @override
  Future<void> checkAndRunCleanupIfNeeded(DateTime nowUtc) async {
    try {
      // Run cleanup if day of month is between 1-7
      if (nowUtc.day >= 1 && nowUtc.day <= 7) {
        await _repository.cleanupOldEntries(nowUtc);
      }
    } catch (e) {
      // Swallow errors as per requirements
    }
  }
}


