import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gate_monitor/data/mock_guest_repository.dart';
import 'package:gate_monitor/models/guest_entry.dart';
import 'package:gate_monitor/models/guest_status.dart';
import 'package:gate_monitor/services/mock_cleanup_service.dart';
import 'package:gate_monitor/state/guest_list_controller.dart';
import 'package:gate_monitor/state/providers.dart';

void main() {
  group('GuestListController', () {
    test('initializes and loads today entries', () async {
      final container = ProviderContainer();
      final controller = container.read(guestListControllerProvider.notifier);

      // Wait for initial load
      await container.read(guestListControllerProvider.future);

      final state = container.read(guestListControllerProvider);
      expect(state.value, isNotNull);
      expect(state.value!.isEmpty, isTrue); // No entries yet

      container.dispose();
    });

    test('addGuest adds entry with beach status by default', () async {
      final container = ProviderContainer();
      final controller = container.read(guestListControllerProvider.notifier);

      await container.read(guestListControllerProvider.future);

      await controller.addGuest(
        guestName: 'John Doe',
        apartment: 'A101',
        personCount: 2,
      );

      final state = container.read(guestListControllerProvider);
      expect(state.value, isNotNull);
      expect(state.value!.length, 1);
      expect(state.value![0].guestName, 'John Doe');
      expect(state.value![0].status, GuestStatus.beach); // Default to beach

      container.dispose();
    });

    test('toggleStatus flips between beach and condo only', () async {
      final container = ProviderContainer();
      final controller = container.read(guestListControllerProvider.notifier);

      await container.read(guestListControllerProvider.future);

      // Add entry
      await controller.addGuest(
        guestName: 'John Doe',
        apartment: 'A101',
        personCount: 1,
      );

      final state1 = container.read(guestListControllerProvider);
      final entryId = state1.value![0].id!;
      expect(state1.value![0].status, GuestStatus.beach);

      // Toggle to condo
      await controller.toggleStatus(entryId);

      final state2 = container.read(guestListControllerProvider);
      expect(state2.value![0].status, GuestStatus.condo);

      // Toggle back to beach
      await controller.toggleStatus(entryId);

      final state3 = container.read(guestListControllerProvider);
      expect(state3.value![0].status, GuestStatus.beach);

      // Verify status is always beach or condo
      expect(
        state3.value![0].status == GuestStatus.beach ||
            state3.value![0].status == GuestStatus.condo,
        isTrue,
      );

      container.dispose();
    });

    test('reload refreshes the list', () async {
      final container = ProviderContainer();
      final controller = container.read(guestListControllerProvider.notifier);

      await container.read(guestListControllerProvider.future);

      // Add entry
      await controller.addGuest(
        guestName: 'John Doe',
        apartment: 'A101',
        personCount: 1,
      );

      final state1 = container.read(guestListControllerProvider);
      expect(state1.value!.length, 1);

      // Reload
      await controller.reload();

      final state2 = container.read(guestListControllerProvider);
      expect(state2.value!.length, 1); // Still one entry

      container.dispose();
    });

    test('status toggle always produces beach or condo', () async {
      final container = ProviderContainer();
      final controller = container.read(guestListControllerProvider.notifier);

      await container.read(guestListControllerProvider.future);

      await controller.addGuest(
        guestName: 'Test',
        apartment: 'A101',
        personCount: 1,
      );

      final state = container.read(guestListControllerProvider);
      final entryId = state.value![0].id!;

      // Toggle multiple times
      for (int i = 0; i < 5; i++) {
        await controller.toggleStatus(entryId);
        final currentState = container.read(guestListControllerProvider);
        final currentStatus = currentState.value![0].status;
        expect(
          currentStatus == GuestStatus.beach ||
              currentStatus == GuestStatus.condo,
          isTrue,
          reason: 'Status after toggle $i was $currentStatus',
        );
      }

      container.dispose();
    });

    test('addGuest always defaults to beach', () async {
      final container = ProviderContainer();
      final controller = container.read(guestListControllerProvider.notifier);

      await container.read(guestListControllerProvider.future);

      // Add multiple entries
      await controller.addGuest(
        guestName: 'Guest 1',
        apartment: 'A101',
        personCount: 1,
      );
      await controller.addGuest(
        guestName: 'Guest 2',
        apartment: 'B202',
        personCount: 2,
      );

      final state = container.read(guestListControllerProvider);
      expect(state.value!.length, 2);

      // All should default to beach
      for (final entry in state.value!) {
        expect(entry.status, GuestStatus.beach);
      }

      container.dispose();
    });
  });
}


