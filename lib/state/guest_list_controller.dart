import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/guest_repository.dart';
import '../models/guest_entry.dart';
import '../models/guest_status.dart';
import '../services/cleanup_service.dart';
import 'providers.dart';

/// State for guest list.
class GuestListState {
  final List<GuestEntry> entries;
  final bool isLoading;
  final String? error;

  const GuestListState({
    required this.entries,
    this.isLoading = false,
    this.error,
  });

  GuestListState copyWith({
    List<GuestEntry>? entries,
    bool? isLoading,
    String? error,
  }) {
    return GuestListState(
      entries: entries ?? this.entries,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

/// Controller for managing guest list state.
class GuestListController extends AsyncNotifier<List<GuestEntry>> {
  @override
  Future<List<GuestEntry>> build() async {
    // On init: call cleanup, then load today's entries
    final cleanupService = ref.read(cleanupServiceProvider);
    final repository = ref.read(guestRepositoryProvider);
    final nowUtc = DateTime.now().toUtc();

    // Run cleanup
    await cleanupService.checkAndRunCleanupIfNeeded(nowUtc);

    // Load today's entries
    return await repository.getTodayEntriesSorted(nowUtc);
  }

  /// Adds a new guest entry.
  Future<void> addGuest({
    required String guestName,
    required String apartment,
    required int personCount,
  }) async {
    final repository = ref.read(guestRepositoryProvider);
    final nowUtc = DateTime.now().toUtc();

    final entry = GuestEntry(
      guestName: guestName,
      apartment: apartment,
      personCount: personCount,
      status: GuestStatus.beach, // Default to beach
      timestamp: nowUtc,
    );

    await repository.insertEntry(entry);

    // Reload today's entries
    await reload();
  }

  /// Toggles the status of a guest entry between beach and condo.
  Future<void> toggleStatus(int id) async {
    final repository = ref.read(guestRepositoryProvider);
    final currentState = state.valueOrNull ?? [];

    final entry = currentState.firstWhere((e) => e.id == id);
    final newStatus = entry.status == GuestStatus.beach
        ? GuestStatus.condo
        : GuestStatus.beach;

    await repository.updateStatus(id, newStatus);

    // Reload today's entries
    await reload();
  }

  /// Reloads today's entries.
  Future<void> reload() async {
    state = const AsyncValue.loading();
    final repository = ref.read(guestRepositoryProvider);
    final nowUtc = DateTime.now().toUtc();
    final entries = await repository.getTodayEntriesSorted(nowUtc);
    state = AsyncValue.data(entries);
  }
}

/// Provider for GuestListController.
final guestListControllerProvider =
    AsyncNotifierProvider<GuestListController, List<GuestEntry>>(() {
  return GuestListController();
});


