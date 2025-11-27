import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/guest_list_controller.dart';
import 'guest_list_item.dart';

class GuestListView extends ConsumerWidget {
  const GuestListView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final guestListAsync = ref.watch(guestListControllerProvider);

    return guestListAsync.when(
      data: (entries) {
        if (entries.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Text(
                'No guests today',
                style: TextStyle(fontSize: 18),
              ),
            ),
          );
        }

        return ListView.builder(
          itemCount: entries.length,
          itemBuilder: (context, index) {
            return GuestListItem(entry: entries[index]);
          },
        );
      },
      loading: () => const Center(
        child: CircularProgressIndicator(),
      ),
      error: (error, stack) => Center(
        child: Text('Error: $error'),
      ),
    );
  }
}


