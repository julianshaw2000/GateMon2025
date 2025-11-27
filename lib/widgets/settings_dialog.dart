import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/providers.dart';

class SettingsDialog extends ConsumerStatefulWidget {
  const SettingsDialog({super.key});

  @override
  ConsumerState<SettingsDialog> createState() => _SettingsDialogState();
}

class _SettingsDialogState extends ConsumerState<SettingsDialog> {
  final _formKey = GlobalKey<FormState>();
  final _gateUrlController = TextEditingController();
  final _adminCodeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final settingsService = ref.read(settingsServiceProvider);
    final url = await settingsService.loadGateUrl();
    setState(() {
      _gateUrlController.text = url;
    });
  }

  @override
  void dispose() {
    _gateUrlController.dispose();
    _adminCodeController.dispose();
    super.dispose();
  }

  bool get _isAdminCodeValid => _adminCodeController.text == '212';

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (!_isAdminCodeValid) {
      return;
    }

    final settingsService = ref.read(settingsServiceProvider);
    await settingsService.saveGateUrl(_gateUrlController.text.trim());

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _reset() async {
    if (!_isAdminCodeValid) {
      return;
    }

    const defaultUrl = 'http://192.168.0.40/relay/0?turn=on&timer=5';
    setState(() {
      _gateUrlController.text = defaultUrl;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Settings'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _gateUrlController,
                decoration: const InputDecoration(
                  labelText: 'Gate URL',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Gate URL is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _adminCodeController,
                decoration: const InputDecoration(
                  labelText: 'Admin Code',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: (_) => setState(() {}), // Rebuild to update button states
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _isAdminCodeValid ? _reset : null,
                    child: const Text('Reset'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _isAdminCodeValid ? _save : null,
                    child: const Text('Save'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}
