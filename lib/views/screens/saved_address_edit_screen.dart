import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/app_controller.dart';
import '../../models/saved_address.dart';

class SavedAddressEditScreen extends StatefulWidget {
  const SavedAddressEditScreen({super.key, this.address});

  final SavedAddress? address;

  @override
  State<SavedAddressEditScreen> createState() => _SavedAddressEditScreenState();
}

class _SavedAddressEditScreenState extends State<SavedAddressEditScreen> {
  final app = Get.find<AppController>();
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _label;
  late final TextEditingController _line1;
  late final TextEditingController _city;
  late final TextEditingController _zip;

  @override
  void initState() {
    super.initState();
    final a = widget.address;
    _label = TextEditingController(text: a?.label ?? '');
    _line1 = TextEditingController(text: a?.line1 ?? '');
    _city = TextEditingController(text: a?.city ?? '');
    _zip = TextEditingController(text: a?.zip ?? '');
  }

  @override
  void dispose() {
    _label.dispose();
    _line1.dispose();
    _city.dispose();
    _zip.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final id = widget.address?.id ?? AppController.newSavedId();
    app.updateSavedAddress(
      SavedAddress(
        id: id,
        label: _label.text.trim(),
        line1: _line1.text.trim(),
        city: _city.text.trim(),
        zip: _zip.text.trim(),
      ),
    );
    Get.back<void>();
    Get.snackbar('Saved', 'Address saved');
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.address != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit address' : 'Add address'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _label,
                  decoration: const InputDecoration(
                    labelText: 'Label',
                    hintText: 'Home, Office…',
                  ),
                  validator: (v) => app.validateRequired(v, 'Label'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _line1,
                  decoration: const InputDecoration(
                    labelText: 'Street / address line',
                  ),
                  maxLines: 2,
                  validator: (v) => app.validateRequired(v, 'Address'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _city,
                  decoration: const InputDecoration(labelText: 'City'),
                  validator: (v) => app.validateRequired(v, 'City'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _zip,
                  decoration: const InputDecoration(
                    labelText: 'Zip / postal code',
                  ),
                  validator: (v) => app.validateRequired(v, 'Zip code'),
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
