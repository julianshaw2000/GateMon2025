import 'guest_repository.dart';
import '../models/guest_entry.dart';
import '../models/guest_status.dart';

/// In-memory mock implementation of GuestRepository.
class MockGuestRepository implements GuestRepository {
  final List<GuestEntry> _entries = [];
  int _nextId = 1;

  @override
  Future<int> insertEntry(GuestEntry entry) async {
    final newEntry = entry.copyWith(id: _nextId++);
    _entries.add(newEntry);
    return newEntry.id!;
  }

  @override
  Future<List<GuestEntry>> getAllEntriesSorted() async {
    // Sort: BEACH first, then CONDO, then by timestamp DESC within each group
    final sorted = List<GuestEntry>.from(_entries);
    sorted.sort((a, b) {
      // First, sort by status: beach comes before condo
      if (a.status != b.status) {
        return a.status == GuestStatus.beach ? -1 : 1;
      }
      // Then by timestamp descending
      return b.timestamp.compareTo(a.timestamp);
    });
    return sorted;
  }

  @override
  Future<List<GuestEntry>> getTodayEntriesSorted(DateTime nowUtc) async {
    final todayStart = DateTime.utc(
      nowUtc.year,
      nowUtc.month,
      nowUtc.day,
    );
    final todayEnd = todayStart.add(const Duration(days: 1));

    final todayEntries = _entries.where((entry) {
      final entryUtc = entry.timestamp.toUtc();
      return entryUtc.isAfter(todayStart) && entryUtc.isBefore(todayEnd);
    }).toList();

    // Sort: BEACH first, then CONDO, then by timestamp DESC
    todayEntries.sort((a, b) {
      if (a.status != b.status) {
        return a.status == GuestStatus.beach ? -1 : 1;
      }
      return b.timestamp.compareTo(a.timestamp);
    });

    return todayEntries;
  }

  @override
  Future<List<GuestEntry>> getAllEntriesByDateDescending() async {
    final sorted = List<GuestEntry>.from(_entries);
    sorted.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return sorted;
  }

  @override
  Future<void> updateStatus(int id, GuestStatus status) async {
    final index = _entries.indexWhere((e) => e.id == id);
    if (index != -1) {
      _entries[index] = _entries[index].copyWith(status: status);
    }
  }

  @override
  Future<void> cleanupOldEntries(DateTime nowUtc) async {
    final cutoffDate = nowUtc.subtract(const Duration(days: 90)); // 3 months
    _entries.removeWhere((entry) => entry.timestamp.toUtc().isBefore(cutoffDate));
  }
}


