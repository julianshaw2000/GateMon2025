import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/guest_list_controller.dart';

class GuestEntryForm extends ConsumerStatefulWidget {
  const GuestEntryForm({super.key});

  @override
  ConsumerState<GuestEntryForm> createState() => _GuestEntryFormState();
}

class _GuestEntryFormState extends ConsumerState<GuestEntryForm> {
  final _formKey = GlobalKey<FormState>();
  final _guestNameController = TextEditingController();
  final _apartmentController = TextEditingController();
  final _personCountController = TextEditingController();

  @override
  void dispose() {
    _guestNameController.dispose();
    _apartmentController.dispose();
    _personCountController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final personCount = int.parse(_personCountController.text);

    await ref.read(guestListControllerProvider.notifier).addGuest(
          guestName: _guestNameController.text.trim(),
          apartment: _apartmentController.text.trim(),
          personCount: personCount,
        );

    // Clear form
    _guestNameController.clear();
    _apartmentController.clear();
    _personCountController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _guestNameController,
                decoration: const InputDecoration(
                  labelText: 'Guest Name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Guest name is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _apartmentController,
                decoration: const InputDecoration(
                  labelText: 'Apartment',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Apartment is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _personCountController,
                decoration: const InputDecoration(
                  labelText: 'Person Count',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Person count is required';
                  }
                  final count = int.tryParse(value);
                  if (count == null || count < 1) {
                    return 'Person count must be at least 1';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Add Guest'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


