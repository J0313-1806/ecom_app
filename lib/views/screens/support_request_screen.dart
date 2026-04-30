// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../models/order_item.dart';

class SupportRequestScreen extends StatelessWidget {
  const SupportRequestScreen({super.key, required this.order});

  final OrderItem order;

  @override
  Widget build(BuildContext context) {
    final reason = 'Defective'.obs;
    return Scaffold(
      appBar: AppBar(title: const Text('Return / Replace')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Order: ${order.product.name}'),
            const SizedBox(height: 12),
            const Text('Choose reason'),
            Obx(
              () => Column(
                children: ['Defective', 'Damaged', 'Not as described']
                    .map(
                      (r) => RadioListTile<String>(
                        value: r,
                        groupValue: reason.value,
                        onChanged: (v) => reason.value = v ?? 'Defective',
                        title: Text(r),
                      ),
                    )
                    .toList(),
              ),
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () =>
                        Get.snackbar('Request sent', 'Replacement initiated'),
                    child: const Text('Replace'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () =>
                        Get.snackbar('Request sent', 'Return initiated'),
                    child: const Text('Return'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
