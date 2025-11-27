import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/guest_repository.dart';
import '../models/guest_entry.dart';
import '../models/guest_status.dart';
import '../state/providers.dart';

class HistoryDialog extends ConsumerWidget {
  const HistoryDialog({super.key});

  String _formatTimestamp(DateTime timestamp) {
    return '${timestamp.year}-${timestamp.month.toString().padLeft(2, '0')}-${timestamp.day.toString().padLeft(2, '0')} ${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
  }

  Widget _buildStatusBadge(GuestStatus status) {
    return Chip(
      label: Text(
        status == GuestStatus.beach ? 'BEACH' : 'CONDO',
        style: const TextStyle(fontSize: 12),
      ),
      backgroundColor: status == GuestStatus.beach ? Colors.blue.shade100 : Colors.grey.shade300,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repository = ref.read(guestRepositoryProvider);

    return AlertDialog(
      title: const Text('History'),
      content: SizedBox(
        width: double.maxFinite,
        child: FutureBuilder<List<GuestEntry>>(
          future: repository.getAllEntriesByDateDescending(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }

            final entries = snapshot.data ?? [];

            if (entries.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Text('No entries found'),
                ),
              );
            }

            return ListView.builder(
              shrinkWrap: true,
              itemCount: entries.length,
              itemBuilder: (context, index) {
                final entry = entries[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  child: ListTile(
                    title: Text(entry.guestName),
                    subtitle: Text(
                      '${entry.apartment} • ${entry.personCount} ${entry.personCount == 1 ? 'person' : 'people'} • ${_formatTimestamp(entry.timestamp)}',
                    ),
                    trailing: _buildStatusBadge(entry.status),
                  ),
                );
              },
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }
}


