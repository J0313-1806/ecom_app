import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/app_controller.dart';
import '../../widgets/wishlist_pulse_button.dart';
import 'checkout_address_screen.dart';

void _showWishlistAnimation(BuildContext context) {
  showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'wishlist-animation',
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 500),
    pageBuilder: (context, primaryAnimation, secondaryAnimation) =>
        const SizedBox.shrink(),
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      return Center(
        child: ScaleTransition(
          scale: CurvedAnimation(parent: animation, curve: Curves.elasticOut),
          child: FadeTransition(
            opacity: animation,
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 12,
                  ),
                ],
              ),
              child: const Icon(Icons.favorite, color: Colors.red, size: 42),
            ),
          ),
        ),
      );
    },
  );
  Future<void>.delayed(const Duration(milliseconds: 650), () {
    if (Get.isDialogOpen ?? false) {
      Get.back<void>();
    }
  });
}

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = Get.find<AppController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Cart')),
      body: Obx(() {
        final items = app.cartProducts;
        if (items.isEmpty) {
          return const Center(child: Text('Your cart is empty.'));
        }
        return Column(
          children: [
            Expanded(
              child: ListView.builder(
                key: Key('cart'),
                itemCount: items.length,
                itemBuilder: (_, index) {
                  final p = items[index];
                  final qty = app.cartQuantities[p.id] ?? 0;
                  return Dismissible(
                    key: UniqueKey(),
                    onDismissed: (direction) {
                      if (direction == DismissDirection.startToEnd) {
                        app.moveToWishlist(p);
                        _showWishlistAnimation(context);
                        items.removeAt(index);
                      } else {
                        app.decreaseFromCart(p);
                        items.removeAt(index);
                      }
                    },
                    background: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.favorite, color: Colors.red),
                          Icon(
                            Icons.delete_outline_outlined,
                            color: Colors.red,
                          ),
                        ],
                      ),
                    ),
                    child: Card(
                      margin: const EdgeInsets.all(10),
                      child: ListTile(
                        leading: CircleAvatar(child: Text(p.imageEmoji)),
                        title: Text(p.name),
                        subtitle: Text('Rs ${p.price.toStringAsFixed(0)}'),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  onPressed: () =>
                                      qty == 1 ? null : app.decreaseFromCart(p),
                                  icon: const Icon(Icons.remove_circle_outline),
                                ),
                                Text('$qty'),
                                IconButton(
                                  onPressed: () => app.addToCart(p),
                                  icon: const Icon(Icons.add_circle_outline),
                                ),
                                Obx(() {
                                  app.wishlistCount.value;
                                  return WishlistPulseButton.iconOnly(
                                    key: ValueKey<bool>(app.isWishlisted(p)),
                                    isWishlisted: app.isWishlisted(p),
                                    onPressed: () => app.moveToWishlist(p),
                                  );
                                }),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: FilledButton(
                onPressed: () => Get.to(() => const CheckoutAddressScreen()),
                child: SizedBox(
                  width: double.infinity,
                  child: Center(
                    child: Text(
                      'Proceed to Buy • Rs ${app.cartTotal.toStringAsFixed(0)}',
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}
