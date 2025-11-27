import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/gate_http_service.dart';
import '../state/providers.dart';
import '../widgets/guest_entry_form.dart';
import '../widgets/guest_list_view.dart';
import '../widgets/history_dialog.dart';
import '../widgets/settings_dialog.dart';

class MainScreen extends ConsumerWidget {
  const MainScreen({super.key});

  Future<void> _openGate(BuildContext context, WidgetRef ref) async {
    final httpService = ref.read(gateHttpServiceProvider);
    final result = await httpService.openGate();

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.success
                ? 'Gate opened successfully'
                : 'Failed to open gate: ${result.error}',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gate Monitor'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => const HistoryDialog(),
              );
            },
            tooltip: 'History',
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => const SettingsDialog(),
              );
            },
            tooltip: 'Settings',
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: ElevatedButton(
              onPressed: () => _openGate(context, ref),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Open Gate'),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          const GuestEntryForm(),
          Expanded(
            child: GuestListView(),
          ),
        ],
      ),
    );
  }
}
