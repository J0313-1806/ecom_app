import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/app_controller.dart';
import '../../models/product.dart';
import '../../widgets/product_card.dart';

class SearchProductsScreen extends StatefulWidget {
  const SearchProductsScreen({super.key});

  @override
  State<SearchProductsScreen> createState() => _SearchProductsScreenState();
}

class _SearchProductsScreenState extends State<SearchProductsScreen> {
  final app = Get.find<AppController>();
  final searchController = TextEditingController();
  final selectedFilterCategory = 'All'.obs;
  final sortOption = 'None'.obs;

  @override
  void initState() {
    super.initState();
    searchController.text = app.searchText.value;
    selectedFilterCategory.value = app.selectedCategory.value;
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<Product> get filteredSearchProducts {
    final keyword = searchController.text.toLowerCase().trim();
    final filtered = app.products.where((p) {
      final matchCategory =
          selectedFilterCategory.value == 'All' ||
          p.category == selectedFilterCategory.value;
      final matchSearch =
          keyword.isEmpty || p.name.toLowerCase().contains(keyword);
      return matchCategory && matchSearch;
    }).toList();

    if (sortOption.value == 'Price: Low to High') {
      filtered.sort((a, b) => a.price.compareTo(b.price));
    } else if (sortOption.value == 'Price: High to Low') {
      filtered.sort((a, b) => b.price.compareTo(a.price));
    }
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Products'),
        actions: [
          IconButton(
            onPressed: () {
              showModalBottomSheet<void>(
                context: context,
                builder: (_) => Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Filter by Category',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: app.categories
                            .map(
                              (cat) => Obx(
                                () => ChoiceChip(
                                  label: Text(cat),
                                  selected: selectedFilterCategory.value == cat,
                                  onSelected: (_) =>
                                      selectedFilterCategory.value = cat,
                                ),
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              );
            },
            icon: const Icon(Icons.filter_alt_outlined),
            tooltip: 'Filter',
          ),
        ],
      ),
      body: Obx(
        () => Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(
                controller: searchController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  hintText: 'Search products...',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Text('Sort:'),
                  const SizedBox(width: 10),
                  DropdownButton<String>(
                    value: sortOption.value,
                    items: const [
                      DropdownMenuItem(value: 'None', child: Text('None')),
                      DropdownMenuItem(
                        value: 'Price: Low to High',
                        child: Text('Price: Low to High'),
                      ),
                      DropdownMenuItem(
                        value: 'Price: High to Low',
                        child: Text('Price: High to Low'),
                      ),
                    ],
                    onChanged: (value) => sortOption.value = value ?? 'None',
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Expanded(
                child: filteredSearchProducts.isEmpty
                    ? const Center(child: Text('No products found'))
                    : ListView(
                        children: filteredSearchProducts
                            .map((p) => ProductCard(product: p))
                            .toList(),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
