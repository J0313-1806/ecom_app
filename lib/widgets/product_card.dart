import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/app_controller.dart';
import '../models/product.dart';
import '../views/screens/product_details_screen.dart';
import 'mini_product_image_slider.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    this.horizontal = false,
    this.showImageCarousel = false,
    this.wishlist = false,
    this.onPressed,
  });

  final Product product;
  final bool horizontal;
  final bool showImageCarousel;
  final bool wishlist;
  final void Function()? onPressed;

  @override
  Widget build(BuildContext context) {
    final app = Get.find<AppController>();
    return Card(
      child: InkWell(
        onTap: () => Get.to(() => ProductDetailsScreen(product: product)),
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          height: horizontal ? 170 : null,
          width: horizontal ? 220 : null,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showImageCarousel && !horizontal)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              product.subtitle,
                              style: const TextStyle(fontSize: 16),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      MiniProductImageSlider(
                        images: app.parsedProductImageUrls(product),
                      ),
                    ],
                  )
                else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          product.imageEmoji,
                          style: const TextStyle(fontSize: 30),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          children: [
                            Text(
                              product.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              product.subtitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text(
                      'Rs ${product.price.toStringAsFixed(0)}',
                      style: const TextStyle(fontSize: 18, color: Colors.red),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Rs ${product.price + 800}',
                      style: const TextStyle(
                        fontSize: 12,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: wishlist ? 12 : 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => app.addToCart(product),
                      style: ElevatedButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        fixedSize: showImageCarousel
                            ? Size.fromWidth(200)
                            : null,
                      ),
                      label: const Text('Add'),
                      icon: const Icon(Icons.add_shopping_cart_outlined),
                    ),
                    if (wishlist)
                      IconButton(
                        onPressed: onPressed,
                        icon: Icon(Icons.delete_outline, color: Colors.red),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
