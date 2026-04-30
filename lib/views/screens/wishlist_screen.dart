import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/app_controller.dart';
import '../../widgets/product_card.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Wishlist')),
      body: GetBuilder<AppController>(
        builder: (controller) {
          if (controller.wishlist.isNotEmpty) {
            final product = controller.wishlist;
            return GridView.builder(
              key: Key('wishlist'),
              padding: const EdgeInsets.all(8),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
              ),
              itemCount: product.length,
              itemBuilder: (_, index) => ProductCard(
                product: product[index],
                wishlist: true,
                onPressed: () {
                  controller.removeWishlist(product[index]);
                  product.removeAt(index);
                },
              ),
            );
          } else {
            return Center(child: Text('No Products found'));
          }
        },
      ),
    );
  }
}
