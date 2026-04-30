import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/app_controller.dart';
import '../../widgets/home_banner_slider.dart';
import '../../widgets/pinned_search_category_delegate.dart';
import '../../widgets/product_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = Get.find<AppController>();
    final bannerData = const [
      ('Mega Sale Week', 'Up to 60% off on top brands', Color(0xFFC5CAE9)),
      (
        'Free Delivery Day',
        'No shipping fee on orders above Rs 499',
        Color(0xFFFFE0B2),
      ),
      (
        'New Arrivals',
        'Discover latest electronics and fashion picks',
        Color(0xFFC8E6C9),
      ),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Ecom App')),
      body: Obx(
        () => CustomScrollView(
          slivers: [
            SliverPersistentHeader(
              pinned: true,
              delegate: PinnedSearchCategoryDelegate(
                app: app,
                selectedCategoryTag: app.selectedCategory.value,
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HomeBannerSlider(bannerData: bannerData),
                    const SizedBox(height: 16),
                    const Text(
                      'Popular Products',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 180,
                      child: app.popularProducts.isEmpty
                          ? const Center(
                              child: Text('No products in this category'),
                            )
                          : ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemBuilder: (_, i) => ProductCard(
                                product: app.popularProducts[i],
                                horizontal: true,
                              ),
                              separatorBuilder: (_, index) =>
                                  const SizedBox(width: 10),
                              itemCount: app.popularProducts.length,
                            ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Cheap Deals',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...app.filteredProducts.map(
                      (p) => ProductCard(product: p, showImageCarousel: true),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Recommended for You',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...app.filteredProducts.reversed.map(
                      (p) => ProductCard(product: p, showImageCarousel: true),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
