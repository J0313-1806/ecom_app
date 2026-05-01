// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/app_controller.dart';
import '../../models/saved_address.dart';
import 'payment_screen.dart';
import 'saved_address_edit_screen.dart';

class CheckoutAddressScreen extends StatefulWidget {
  const CheckoutAddressScreen({super.key});

  @override
  State<CheckoutAddressScreen> createState() => _CheckoutAddressScreenState();
}

class _CheckoutAddressScreenState extends State<CheckoutAddressScreen> {
  late final AppController app;

  /// `__manual__` = use the text fields only; otherwise a [SavedAddress.id].
  late String _addressChoice;

  @override
  void initState() {
    super.initState();
    app = Get.find<AppController>();
    final saved = app.savedAddresses;
    if (saved.isNotEmpty) {
      _addressChoice = saved.first.id;
      _applySaved(saved.first);
    } else {
      _addressChoice = '__manual__';
    }
  }

  void _applySaved(SavedAddress a) {
    app.addressController.text = a.line1;
    app.cityController.text = a.city;
    app.zipController.text = a.zip;
  }

  bool _addressFieldsValid() {
    return app.addressController.text.trim().isNotEmpty &&
        app.cityController.text.trim().isNotEmpty &&
        app.zipController.text.trim().isNotEmpty;
  }

  Future<void> _openAddAddress() async {
    await Get.to(() => const SavedAddressEditScreen());
    if (!mounted) return;
    final s = app.savedAddresses;
    if (s.isEmpty) {
      setState(() {});
      return;
    }
    final newest = s.reduce(
      (a, b) => int.parse(a.id) > int.parse(b.id) ? a : b,
    );
    setState(() {
      _addressChoice = newest.id;
      _applySaved(newest);
    });
  }

  void _onSelectSaved(String id, List<SavedAddress> saved) {
    final a = saved.firstWhere((e) => e.id == id);
    setState(() {
      _addressChoice = id;
      _applySaved(a);
    });
  }

  void _proceed() {
    if (!_addressFieldsValid()) {
      Get.snackbar('Address', 'Please fill address, city, and zip.');
      return;
    } else {
      if (app.saveAddress.value) {
        final id = AppController.newSavedId();
        app.updateSavedAddress(
          SavedAddress(
            id: id,
            label: 'New',
            line1: app.addressController.text.trim(),
            city: app.cityController.text.trim(),
            zip: app.zipController.text.trim(),
          ),
        );
      }
    }
    Get.to(() => const PaymentScreen());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Delivery Address')),
      body: GetBuilder<AppController>(
        builder: (controller) {
          final saved = controller.savedAddresses;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (saved.isNotEmpty) ...[
                Text(
                  'Saved addresses',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                ...saved.map(
                  (a) => RadioListTile<String>(
                    value: a.id,
                    groupValue: _addressChoice,
                    onChanged: (v) {
                      if (v == null) return;
                      _onSelectSaved(v, saved);
                    },
                    title: Text(a.label),
                    subtitle: Text('${a.line1}, ${a.city} ${a.zip}'),
                  ),
                ),
                RadioListTile<String>(
                  value: '__manual__',
                  groupValue: _addressChoice,
                  onChanged: (v) {
                    if (v == null) return;
                    setState(() => _addressChoice = '__manual__');
                    app.addressController.clear();
                    app.cityController.clear();
                    app.zipController.clear();
                  },
                  title: const Text('Enter a different address'),
                  subtitle: const Text('Use the fields below'),
                ),
                const SizedBox(height: 8),
                const SizedBox(height: 24),
              ] else ...[
                OutlinedButton.icon(
                  onPressed: _openAddAddress,
                  icon: const Icon(Icons.add_location_alt_outlined),
                  label: const Text('Add address to saved'),
                ),
                const SizedBox(height: 16),
              ],
              Text(
                'Delivery details',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: app.addressController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(labelText: 'Address line'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: app.cityController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(labelText: 'City'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: app.zipController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(labelText: 'Zip Code'),
              ),
              const SizedBox(height: 12),
              Obx(
                () => CheckboxListTile(
                  value: app.saveAddress.value,
                  onChanged: (v) {
                    app.saveAddress.value = v ?? true;
                  },
                  title: const Text('Save this address'),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _proceed,
                child: const Text('Proceed to Payment'),
              ),
            ],
          );
        },
      ),
    );
  }
}
