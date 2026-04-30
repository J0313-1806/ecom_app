import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/app_controller.dart';
import '../../models/saved_card.dart';

class SavedCardEditScreen extends StatefulWidget {
  const SavedCardEditScreen({super.key, this.card});

  final SavedCard? card;

  @override
  State<SavedCardEditScreen> createState() => _SavedCardEditScreenState();
}

class _SavedCardEditScreenState extends State<SavedCardEditScreen> {
  final app = Get.find<AppController>();
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _pan;
  late final TextEditingController _holder;
  late final TextEditingController _expiry;

  bool get _isEdit => widget.card != null;

  @override
  void initState() {
    super.initState();
    final c = widget.card;
    _pan = TextEditingController();
    _holder = TextEditingController(text: c?.holderName ?? '');
    _expiry = TextEditingController(text: c?.expiry ?? '');
  }

  @override
  void dispose() {
    _pan.dispose();
    _holder.dispose();
    _expiry.dispose();
    super.dispose();
  }

  String? _validateExpiry(String? v) {
    final err = app.validateRequired(v, 'Expiry');
    if (err != null) return err;
    if (!RegExp(r'^\d{2}/\d{2}$').hasMatch(v!.trim())) {
      return 'Use MM/YY';
    }
    return null;
  }

  String? _validatePan(String? v) {
    final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
    if (digits.length < 4) {
      return 'Enter at least 4 digits of the card number';
    }
    return null;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    if (_isEdit) {
      final c = widget.card!;
      app.upsertSavedCard(
        SavedCard(
          id: c.id,
          holderName: _holder.text.trim(),
          lastFour: c.lastFour,
          expiry: _expiry.text.trim(),
        ),
      );
    } else {
      final lastFour = AppController.lastFourFromPanInput(_pan.text);
      app.upsertSavedCard(
        SavedCard(
          id: AppController.newSavedId(),
          holderName: _holder.text.trim(),
          lastFour: lastFour,
          expiry: _expiry.text.trim(),
        ),
      );
    }
    Get.back<void>();
    Get.snackbar('Saved', 'Card saved');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit card' : 'Add card'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_isEdit) ...[
                  InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Card number',
                      helperText:
                          'Only last digits are stored; full number is not kept',
                    ),
                    child: Text('•••• ${widget.card!.lastFour}'),
                  ),
                  const SizedBox(height: 12),
                ] else ...[
                  TextFormField(
                    controller: _pan,
                    decoration: const InputDecoration(
                      labelText: 'Card number',
                      hintText: '16 digits',
                      helperText: 'Only the last 4 digits are saved on device',
                    ),
                    keyboardType: TextInputType.number,
                    validator: _validatePan,
                  ),
                  const SizedBox(height: 12),
                ],
                TextFormField(
                  controller: _holder,
                  decoration: const InputDecoration(labelText: 'Name on card'),
                  validator: (v) => app.validateRequired(v, 'Name'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _expiry,
                  decoration: const InputDecoration(
                    labelText: 'Expiry',
                    hintText: 'MM/YY',
                  ),
                  validator: _validateExpiry,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _save,
                  child: const Text('Save'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
