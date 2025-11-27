/// Abstract service for cleaning up old guest entries.
abstract class CleanupService {
  /// Checks if cleanup is needed (based on day of month) and runs it if so.
  /// Swallows any errors that occur during cleanup.
  Future<void> checkAndRunCleanupIfNeeded(DateTime nowUtc);
}


