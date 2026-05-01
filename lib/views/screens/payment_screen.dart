// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/app_controller.dart';
import '../../models/saved_card.dart';
import 'saved_card_edit_screen.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  late final AppController app;
  late final TextEditingController _pan;
  late final TextEditingController _holder;
  late final TextEditingController _expiry;
  /// `__new__` = enter card below; otherwise a [SavedCard.id].
  late String _cardChoice;

  @override
  void initState() {
    super.initState();
    app = Get.find<AppController>();
    _pan = TextEditingController();
    _holder = TextEditingController();
    _expiry = TextEditingController();
    final cards = app.savedCards;
    if (cards.isNotEmpty) {
      _cardChoice = cards.first.id;
      _applySavedCard(cards.first);
    } else {
      _cardChoice = '__new__';
    }
  }

  @override
  void dispose() {
    _pan.dispose();
    _holder.dispose();
    _expiry.dispose();
    super.dispose();
  }

  void _applySavedCard(SavedCard c) {
    _holder.text = c.holderName;
    _expiry.text = c.expiry;
    _pan.clear();
  }

  void _onSelectSavedCard(String id, List<SavedCard> cards) {
    final c = cards.firstWhere((e) => e.id == id);
    setState(() {
      _cardChoice = id;
      _applySavedCard(c);
    });
  }

  Future<void> _openAddCard() async {
    await Get.to(() => const SavedCardEditScreen());
    if (!mounted) return;
    final cards = app.savedCards;
    if (cards.isEmpty) {
      setState(() {
        _cardChoice = '__new__';
        _holder.clear();
        _expiry.clear();
        _pan.clear();
      });
      return;
    }
    final newest = cards.reduce(
      (a, b) => int.parse(a.id) > int.parse(b.id) ? a : b,
    );
    setState(() {
      _cardChoice = newest.id;
      _applySavedCard(newest);
    });
  }

  String? _validateExpiry(String v) {
    if (v.trim().isEmpty) return 'Required';
    if (!RegExp(r'^\d{2}/\d{2}$').hasMatch(v.trim())) return 'Use MM/YY';
    return null;
  }

  bool _validateCardForPlaceOrder(List<SavedCard> saved) {
    if (app.selectedPaymentMethod.value != 'Card') return true;
    if (_cardChoice == '__new__') {
      final digits = _pan.text.replaceAll(RegExp(r'\D'), '');
      if (digits.length < 4) {
        Get.snackbar('Card', 'Enter at least 4 digits of the card number.');
        return false;
      }
      if (_holder.text.trim().isEmpty) {
        Get.snackbar('Card', 'Enter name on card.');
        return false;
      }
      final expErr = _validateExpiry(_expiry.text);
      if (expErr != null) {
        Get.snackbar('Card', expErr);
        return false;
      }
      return true;
    }
    if (_holder.text.trim().isEmpty || _expiry.text.trim().isEmpty) {
      Get.snackbar('Card', 'Name and expiry are required.');
      return false;
    }
    final expErr = _validateExpiry(_expiry.text);
    if (expErr != null) {
      Get.snackbar('Card', expErr);
      return false;
    }
    return true;
  }

  void _maybePersistNewCard() {
    if (app.selectedPaymentMethod.value != 'Card') return;
    if (_cardChoice != '__new__') return;
    if (!app.saveCardForFuture.value) return;
    app.upsertSavedCard(
      SavedCard(
        id: AppController.newSavedId(),
        holderName: _holder.text.trim(),
        lastFour: AppController.lastFourFromPanInput(_pan.text),
        expiry: _expiry.text.trim(),
      ),
    );
  }

  void _placeOrder(List<SavedCard> saved) {
    if (!_validateCardForPlaceOrder(saved)) return;
    _maybePersistNewCard();
    app.placeOrder();
    Get.offAllNamed<void>('/home');
  }

  Widget _buildCardPaymentSection() {
    return GetBuilder<AppController>(
      builder: (controller) {
        final saved = controller.savedCards;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (saved.isNotEmpty) ...[
              Text(
                'Saved cards',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 4),
              ...saved.map(
                (c) => RadioListTile<String>(
                  value: c.id,
                  groupValue: _cardChoice,
                  onChanged: (v) {
                    if (v == null) return;
                    _onSelectSavedCard(v, saved);
                  },
                  title: Text('•••• ${c.lastFour}'),
                  subtitle: Text('${c.holderName} · ${c.expiry}'),
                ),
              ),
              RadioListTile<String>(
                value: '__new__',
                groupValue: _cardChoice,
                onChanged: (v) {
                  if (v == null) return;
                  setState(() {
                    _cardChoice = '__new__';
                    _holder.clear();
                    _expiry.clear();
                    _pan.clear();
                  });
                },
                title: const Text('Use a new card'),
                subtitle: const Text('Enter details below'),
              ),
              OutlinedButton.icon(
                onPressed: _openAddCard,
                icon: const Icon(Icons.add_card_outlined),
                label: const Text('Add new saved card'),
              ),
              const SizedBox(height: 16),
            ] else ...[
              OutlinedButton.icon(
                onPressed: _openAddCard,
                icon: const Icon(Icons.add_card_outlined),
                label: const Text('Add card to saved'),
              ),
              const SizedBox(height: 12),
            ],
            if (_cardChoice == '__new__') ...[
              TextField(
                controller: _pan,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Card number',
                  helperText: 'Only last 4 digits are kept if you save',
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 8),
            ],
            TextField(
              controller: _holder,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(labelText: 'Name on Card'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _expiry,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Expiry (MM/YY)',
              ),
            ),
            Obx(
              () => CheckboxListTile(
                value: app.saveCardForFuture.value,
                onChanged: (v) => app.saveCardForFuture.value = v ?? true,
                title: const Text('Save card for future use'),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payment')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Obx(
            () => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                RadioListTile<String>(
                  value: 'Card',
                  groupValue: app.selectedPaymentMethod.value,
                  onChanged: (v) =>
                      app.selectedPaymentMethod.value = v ?? 'Card',
                  title: const Text('Credit / Debit Card'),
                ),
                if (app.selectedPaymentMethod.value == 'Card')
                  _buildCardPaymentSection(),
                RadioListTile<String>(
                  value: 'UPI',
                  groupValue: app.selectedPaymentMethod.value,
                  onChanged: (v) =>
                      app.selectedPaymentMethod.value = v ?? 'UPI',
                  title: const Text('UPI'),
                ),
                RadioListTile<String>(
                  value: 'COD',
                  groupValue: app.selectedPaymentMethod.value,
                  onChanged: (v) =>
                      app.selectedPaymentMethod.value = v ?? 'COD',
                  title: const Text('Cash on Delivery'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => _placeOrder(app.savedCards),
            child: const Text('Place Order'),
          ),
        ],
      ),
    );
  }
}
