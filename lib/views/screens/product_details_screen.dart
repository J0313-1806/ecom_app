import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/app_controller.dart';
import '../../models/product.dart';
import '../../widgets/product_network_image.dart';
import '../../widgets/wishlist_pulse_button.dart';

class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({super.key, required this.product});

  final Product product;

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  late final PageController _imageController;
  int _selectedImage = 0;

  @override
  void initState() {
    super.initState();
    _imageController = PageController(viewportFraction: 0.82);
  }

  @override
  void dispose() {
    _imageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = Get.find<AppController>();
    final product = widget.product;
    final imageUrls = app.parsedProductImageUrls(product);
    final rating = app.productRating(product);
    return Scaffold(
      appBar: AppBar(title: Text(product.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SizedBox(
            height: 220,
            child: imageUrls.isEmpty
                ? const Center(child: Text('No image found'))
                : PageView.builder(
                    controller: _imageController,
                    itemCount: imageUrls.length,
                    onPageChanged: (value) =>
                        setState(() => _selectedImage = value),
                    itemBuilder: (_, index) {
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: _selectedImage == index ? 0 : 10,
                        ),
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: Colors.grey.shade200,
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: ProductNetworkImage(
                            imageUrl: imageUrls[index],
                            fit: BoxFit.cover,
                          ),
                        ),
                      );
                    },
                  ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              imageUrls.isEmpty ? 0 : imageUrls.length,
              (index) => AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: _selectedImage == index ? 20 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: _selectedImage == index
                      ? Theme.of(context).colorScheme.primary
                      : Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(product.name, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.star, color: Colors.amber.shade700, size: 20),
              const SizedBox(width: 4),
              Text('$rating'),
              const SizedBox(width: 8),
              Text('Brand: ${app.productBrand(product)}'),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Rs ${product.price.toStringAsFixed(0)}',
            style: const TextStyle(fontSize: 22),
          ),
          Text(product.subtitle),
          const SizedBox(height: 12),
          Text(
            app.productDescription(product),
            style: const TextStyle(height: 1.4),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Category: ${product.category}'),
                  const SizedBox(height: 4),
                  Text(app.productDeliveryText(product)),
                  const SizedBox(height: 4),
                  const Text('Easy 7-day return and replacement available'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Obx(() {
            app.wishlistCount.value;
            app.cartUpdateTick.value;
            final wishlisted = app.isWishlisted(product);
            final qty = app.cartQuantities[product.id] ?? 0;
            return Row(
              children: [
                Expanded(
                  child: WishlistPulseButton(
                    key: ValueKey<bool>(wishlisted),
                    isWishlisted: wishlisted,
                    label: wishlisted ? 'Wishlisted' : 'Add to Wishlist',
                    onPressed: () => app.addWishlist(product),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => app.addToCart(product),
                    child: Text(qty > 0 ? 'In Cart ($qty)' : 'Add to Cart'),
                  ),
                ),
              ],
            );
          }),
          const SizedBox(height: 10),
          Obx(() {
            app.wishlistCount.value;
            app.cartUpdateTick.value;
            final wishlisted = app.isWishlisted(product);
            final qty = app.cartQuantities[product.id] ?? 0;
            return Text(
              'Status: ${wishlisted ? "Wishlisted" : "Not wishlisted"} • '
              '${qty > 0 ? "In cart ($qty)" : "Not in cart"}',
            );
          }),
        ],
      ),
    );
  }
}
