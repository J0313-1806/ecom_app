import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/app_controller.dart';
import 'product_details_screen.dart';
import 'support_request_screen.dart';

class PastOrdersScreen extends StatelessWidget {
  const PastOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Past Orders')),
      body: GetBuilder<AppController>(
        builder: (app) {
          final list = app.orders;
          if (list.isEmpty) {
            return const Center(child: Text('No past orders yet.'));
          }
          return ListView.builder(
            key: Key('orders'),
            itemCount: list.length,
            itemBuilder: (_, index) {
              final o = list[index];
              return Card(
                margin: const EdgeInsets.all(12),
                child: ListTile(
                  leading: GestureDetector(
                    onTap: () =>
                        Get.to(() => ProductDetailsScreen(product: o.product)),
                    child: CircleAvatar(child: Text(o.product.imageEmoji)),
                  ),
                  title: Text(o.product.name),
                  subtitle: Text('Qty: ${o.quantity} • ${o.status}'),
                  trailing: Wrap(
                    spacing: 8,
                    children: [
                      TextButton(
                        onPressed: () => app.addToCart(o.product),
                        child: const Text('Buy Again'),
                      ),
                      TextButton(
                        onPressed: () =>
                            Get.to(() => SupportRequestScreen(order: o)),
                        child: const Text('Support'),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
