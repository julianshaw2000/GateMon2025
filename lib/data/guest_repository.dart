import '../models/guest_entry.dart';
import '../models/guest_status.dart';

/// Abstract repository for guest entries.
/// Implementations handle storage and retrieval of guest entries.
abstract class GuestRepository {
  /// Inserts a new guest entry and returns its ID.
  Future<int> insertEntry(GuestEntry entry);

  /// Returns all entries sorted by status (BEACH first, then CONDO),
  /// then by timestamp descending within each group.
  Future<List<GuestEntry>> getAllEntriesSorted();

  /// Returns entries for today (UTC) sorted by status (BEACH first, then CONDO),
  /// then by timestamp descending within each group.
  Future<List<GuestEntry>> getTodayEntriesSorted(DateTime nowUtc);

  /// Returns all entries sorted by date descending (most recent first).
  Future<List<GuestEntry>> getAllEntriesByDateDescending();

  /// Updates the status of an entry by ID.
  Future<void> updateStatus(int id, GuestStatus status);

  /// Removes entries older than 3 months from the given UTC time.
  Future<void> cleanupOldEntries(DateTime nowUtc);
}


