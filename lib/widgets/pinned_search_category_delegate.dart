import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/app_controller.dart';
import '../views/screens/search_products_screen.dart';

class PinnedSearchCategoryDelegate extends SliverPersistentHeaderDelegate {
  PinnedSearchCategoryDelegate({
    required this.app,
    required this.selectedCategoryTag,
  });

  final AppController app;
  /// Snapshot when this delegate was created so [shouldRebuild] can compare
  /// delegates without reading the same [Rx] twice (which always matches).
  final String selectedCategoryTag;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
        child: Column(
          children: [
            SearchBar(
              hintText: 'Search products...',
              readOnly: true,
              onTap: () => Get.to(() => const SearchProductsScreen()),
              leading: const Icon(Icons.search),
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: app.categories.length,
                separatorBuilder: (_, index) => const SizedBox(width: 8),
                itemBuilder: (_, index) {
                  final cat = app.categories[index];
                  return ChoiceChip(
                    label: Text(cat),
                    selected: app.selectedCategory.value == cat,
                    onSelected: (_) => app.selectedCategory.value = cat,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  double get maxExtent => 140;

  @override
  double get minExtent => 135;

  @override
  bool shouldRebuild(covariant PinnedSearchCategoryDelegate oldDelegate) {
    return oldDelegate.selectedCategoryTag != selectedCategoryTag;
  }
}
