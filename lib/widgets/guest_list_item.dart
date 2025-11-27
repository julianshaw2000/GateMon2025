import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/guest_entry.dart';
import '../models/guest_status.dart';
import '../state/guest_list_controller.dart';

class GuestListItem extends ConsumerWidget {
  final GuestEntry entry;

  const GuestListItem({
    super.key,
    required this.entry,
  });

  void _showDetailsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(entry.guestName),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Apartment: ${entry.apartment}'),
            Text('Person Count: ${entry.personCount}'),
            Text('Status: ${entry.status == GuestStatus.beach ? "BEACH" : "CONDO"}'),
            Text('Time: ${_formatTimestamp(entry.timestamp)}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isBeach = entry.status == GuestStatus.beach;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        title: Text(entry.guestName),
        subtitle: Text('${entry.apartment} • ${entry.personCount} ${entry.personCount == 1 ? 'person' : 'people'}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isBeach ? 'BEACH' : 'CONDO',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isBeach ? Colors.blue : Colors.grey[700],
              ),
            ),
            const SizedBox(width: 8),
            Switch(
              value: isBeach, // BEACH = ON, CONDO = OFF
              onChanged: (value) {
                ref.read(guestListControllerProvider.notifier).toggleStatus(entry.id!);
              },
            ),
          ],
        ),
        onTap: () => _showDetailsDialog(context),
      ),
    );
  }
}


