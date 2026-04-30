// ignore_for_file: deprecated_member_use

import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../controllers/app_controller.dart';
import '../models/order_item.dart';
import '../models/product.dart';

/// Uses [AppController.parseProductImageUrl] (http-compatible [Uri]) then loads
/// pixels with [CachedNetworkImage] (cache + progress + errors).
class ProductNetworkImage extends StatelessWidget {
  const ProductNetworkImage({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
  });

  final String imageUrl;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final app = Get.find<AppController>();
    final resolved = app.parseProductImageUrl(imageUrl);
    if (resolved == null) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(8),
          child: Text('No image found'),
        ),
      );
    }

    return CachedNetworkImage(
      imageUrl: resolved,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      progressIndicatorBuilder: (context, _, progress) {
        return Center(
          child: CircularProgressIndicator(
            value: progress.progress,
          ),
        );
      },
      errorWidget: (context, _, _) => const Center(
        child: Padding(
          padding: EdgeInsets.all(8),
          child: Text('No image found'),
        ),
      ),
    );
  }
}

class EcommerceApp extends StatelessWidget {
  const EcommerceApp({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(seedColor: Colors.indigo);
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Modern Ecom',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme,
        scaffoldBackgroundColor: Colors.grey.shade50,
        appBarTheme: const AppBarTheme(centerTitle: false),
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final app = Get.find<AppController>();
  int tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      app.cartUpdateTick.value;
      if (!app.isLoggedIn.value) {
        return const LoginScreen();
      }
      final screens = const [
        HomeScreen(),
        ProfileScreen(),
        CartScreen(),
        SettingsScreen(),
      ];
      return Scaffold(
        body: screens[tabIndex],
        bottomNavigationBar: NavigationBar(
          selectedIndex: tabIndex,
          onDestinationSelected: (value) => setState(() => tabIndex = value),
          destinations: [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              label: 'Profile',
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: app.cartItemCount > 0,
                label: Text('${app.cartItemCount}'),
                child: Icon(Icons.shopping_cart_outlined),
              ),
              label: 'Cart',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              label: 'Settings',
            ),
          ],
        ),
      );
    });
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final app = Get.find<AppController>();
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: app.emailController,
                keyboardType: TextInputType.emailAddress,
                validator: app.validateEmail,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: app.passwordController,
                obscureText: true,
                validator: app.validatePassword,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  prefixIcon: Icon(Icons.lock_outline),
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Get.to(() => const ForgotPasswordScreen()),
                  child: const Text('Forgot Password?'),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () {
                  if (_formKey.currentState!.validate() && app.login()) {
                    Get.offAll(() => const AuthGate());
                  }
                },
                child: const SizedBox(
                  width: double.infinity,
                  child: Center(child: Text('Login')),
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Get.to(() => const SignupScreen()),
                child: const Text('New user? Sign up'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = Get.find<AppController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Forgot Password')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: app.emailController,
              decoration: const InputDecoration(
                labelText: 'Registered Email',
                prefixIcon: Icon(Icons.mail_outline),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: app.forgotPassword,
              child: const SizedBox(
                width: double.infinity,
                child: Center(child: Text('Send Recovery Link')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final app = Get.find<AppController>();
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign up')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: app.nameController,
                  validator: (value) => app.validateRequired(value, 'Name'),
                  decoration: const InputDecoration(labelText: 'Name'),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: app.emailController,
                  keyboardType: TextInputType.emailAddress,
                  validator: app.validateEmail,
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: app.phoneController,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: app.validatePhone,
                  decoration: const InputDecoration(labelText: 'Phone Number'),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: app.passwordController,
                  obscureText: true,
                  validator: app.validatePassword,
                  decoration: const InputDecoration(labelText: 'Password'),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      app.signUp();
                      Get.offAll(() => const AuthGate());
                    }
                  },
                  child: const Text('Create Account'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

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
              delegate: _PinnedSearchAndCategoryDelegate(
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
                    _HomeBannerSlider(bannerData: bannerData),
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

class _HomeBannerSlider extends StatefulWidget {
  const _HomeBannerSlider({required this.bannerData});

  final List<(String, String, Color)> bannerData;

  @override
  State<_HomeBannerSlider> createState() => _HomeBannerSliderState();
}

class _HomeBannerSliderState extends State<_HomeBannerSlider> {
  late final PageController _pageController;
  Timer? _timer;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.88);
    _timer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!_pageController.hasClients) return;
      _currentPage = (_currentPage + 1) % widget.bannerData.length;
      _pageController.animateToPage(
        _currentPage,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 150,
      child: PageView.builder(
        controller: _pageController,
        itemCount: widget.bannerData.length,
        onPageChanged: (index) => _currentPage = index,
        itemBuilder: (_, index) {
          final banner = widget.bannerData[index];
          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: _BannerCard(
              title: banner.$1,
              subtitle: banner.$2,
              color: banner.$3,
            ),
          );
        },
      ),
    );
  }
}

class _PinnedSearchAndCategoryDelegate extends SliverPersistentHeaderDelegate {
  _PinnedSearchAndCategoryDelegate({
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
  bool shouldRebuild(covariant _PinnedSearchAndCategoryDelegate oldDelegate) {
    return oldDelegate.selectedCategoryTag != selectedCategoryTag;
  }
}

class _BannerCard extends StatelessWidget {
  const _BannerCard({
    required this.title,
    required this.subtitle,
    required this.color,
  });

  final String title;
  final String subtitle;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(subtitle),
        ],
      ),
    );
  }
}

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
                      _MiniProductImageSlider(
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

class _MiniProductImageSlider extends StatefulWidget {
  const _MiniProductImageSlider({required this.images});

  final List<String> images;

  @override
  State<_MiniProductImageSlider> createState() =>
      _MiniProductImageSliderState();
}

class _MiniProductImageSliderState extends State<_MiniProductImageSlider> {
  late final PageController _controller;

  @override
  void initState() {
    super.initState();
    _controller = PageController(viewportFraction: 1);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.images;
    return Container(
      width: 110,
      height: 110,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: Colors.grey.shade100,
      ),
      child: images.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(8),
                child: Text('No image found'),
              ),
            )
          : ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: PageView.builder(
                controller: _controller,
                itemCount: images.length,
                itemBuilder: (_, index) => ProductNetworkImage(
                  imageUrl: images[index],
                  fit: BoxFit.cover,
                ),
              ),
            ),
    );
  }
}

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

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = Get.find<AppController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: const Icon(Icons.manage_accounts_outlined),
            title: const Text('Account'),
            subtitle: Text(app.currentAccount?.email ?? 'No account'),
            onTap: () => Get.to(() => const AccountDetailsScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.favorite_border),
            title: const Text('Wishlist'),
            onTap: () => Get.to(() => const WishlistScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.shopping_bag_outlined),
            title: const Text('Orders'),
            onTap: () => Get.to(() => const PastOrdersScreen()),
          ),
          const ListTile(
            leading: Icon(Icons.location_on_outlined),
            title: Text('Saved Addresses'),
            subtitle: Text('Home, Office'),
          ),
          const ListTile(
            leading: Icon(Icons.credit_card_outlined),
            title: Text('Saved Cards'),
            subtitle: Text('**** **** **** 9087'),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () {
              app.logout();
              Get.offAll(() => const AuthGate());
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}

class AccountDetailsScreen extends StatefulWidget {
  const AccountDetailsScreen({super.key});

  @override
  State<AccountDetailsScreen> createState() => _AccountDetailsScreenState();
}

class _AccountDetailsScreenState extends State<AccountDetailsScreen> {
  final app = Get.find<AppController>();
  final _formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  bool isEditing = false;

  @override
  void initState() {
    super.initState();
    final account = app.currentAccount;
    if (account != null) {
      nameController.text = account.name;
      emailController.text = account.email;
      phoneController.text = account.phone;
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final account = app.currentAccount;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Account Details'),
        actions: [
          if (account != null)
            IconButton(
              onPressed: () {
                setState(() {
                  isEditing = !isEditing;
                  if (!isEditing) {
                    nameController.text = account.name;
                    emailController.text = account.email;
                    phoneController.text = account.phone;
                  }
                });
              },
              icon: Icon(isEditing ? Icons.close : Icons.edit_outlined),
              tooltip: isEditing ? 'Cancel' : 'Edit',
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: account == null
            ? const Text('No account found.')
            : Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: nameController,
                      enabled: isEditing,
                      validator: (value) => app.validateRequired(value, 'Name'),
                      decoration: const InputDecoration(labelText: 'Name'),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: emailController,
                      enabled: isEditing,
                      keyboardType: TextInputType.emailAddress,
                      validator: app.validateEmail,
                      decoration: const InputDecoration(labelText: 'Email'),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: phoneController,
                      enabled: isEditing,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: app.validatePhone,
                      decoration: const InputDecoration(
                        labelText: 'Phone Number',
                      ),
                    ),
                    const Spacer(),
                    if (isEditing)
                      FilledButton(
                        onPressed: () {
                          if (!_formKey.currentState!.validate()) return;
                          final isSaved = app.updateAccount(
                            name: nameController.text,
                            email: emailController.text,
                            phone: phoneController.text,
                          );
                          if (isSaved) {
                            setState(() => isEditing = false);
                          }
                        },
                        child: const SizedBox(
                          width: double.infinity,
                          child: Center(child: Text('Save')),
                        ),
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}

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

class PastOrdersScreen extends StatelessWidget {
  const PastOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // final app = Get.find<AppController>();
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
                      // color: Colors.red,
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

class CheckoutAddressScreen extends StatelessWidget {
  const CheckoutAddressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = Get.find<AppController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Delivery Address')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: app.addressController,
            decoration: const InputDecoration(labelText: 'Address line'),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: app.cityController,
            decoration: const InputDecoration(labelText: 'City'),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: app.zipController,
            decoration: const InputDecoration(labelText: 'Zip Code'),
          ),
          const SizedBox(height: 12),
          Obx(
            () => CheckboxListTile(
              value: app.saveAddress.value,
              onChanged: (v) => app.saveAddress.value = v ?? true,
              title: const Text('Save this address'),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => Get.to(() => const PaymentScreen()),
            child: const Text('Proceed to Payment'),
          ),
        ],
      ),
    );
  }
}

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

class WishlistPulseButton extends StatefulWidget {
  const WishlistPulseButton({
    super.key,
    required this.isWishlisted,
    required this.label,
    required this.onPressed,
  }) : iconOnly = false;

  const WishlistPulseButton.iconOnly({
    super.key,
    required this.isWishlisted,
    required this.onPressed,
  }) : label = '',
       iconOnly = true;

  final bool isWishlisted;
  final String label;
  final VoidCallback onPressed;
  final bool iconOnly;

  @override
  State<WishlistPulseButton> createState() => _WishlistPulseButtonState();
}

class _WishlistPulseButtonState extends State<WishlistPulseButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _scale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1, end: 1.35), weight: 55),
      TweenSequenceItem(tween: Tween(begin: 1.35, end: 1), weight: 45),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleTap() async {
    await _controller.forward(from: 0);
    widget.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    final icon = AnimatedBuilder(
      animation: _scale,
      builder: (_, child) => Transform.scale(scale: _scale.value, child: child),
      child: Icon(
        widget.isWishlisted ? Icons.favorite : Icons.favorite_border,
        color: Colors.red,
      ),
    );

    if (widget.iconOnly) {
      return GestureDetector(onTap: _handleTap, child: icon);
    }

    return OutlinedButton.icon(
      onPressed: _handleTap,
      icon: icon,
      label: Text(widget.label),
    );
  }
}

class PaymentScreen extends StatelessWidget {
  const PaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = Get.find<AppController>();
    final cardNumberController = TextEditingController();
    final cardNameController = TextEditingController();
    final cardExpiryController = TextEditingController();
    return Scaffold(
      appBar: AppBar(title: const Text('Payment')),
      body: Obx(
        () => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            RadioListTile<String>(
              value: 'Card',
              groupValue: app.selectedPaymentMethod.value,
              onChanged: (v) => app.selectedPaymentMethod.value = v ?? 'Card',
              title: const Text('Credit / Debit Card'),
            ),
            if (app.selectedPaymentMethod.value == 'Card') ...[
              TextField(
                controller: cardNumberController,
                decoration: const InputDecoration(labelText: 'Card Number'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: cardNameController,
                decoration: const InputDecoration(labelText: 'Name on Card'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: cardExpiryController,
                decoration: const InputDecoration(labelText: 'Expiry Date'),
              ),
              Obx(
                () => CheckboxListTile(
                  value: app.saveCardForFuture.value,
                  onChanged: (v) => app.saveCardForFuture.value = v ?? true,
                  title: const Text('Save card for future use'),
                ),
              ),
            ],
            RadioListTile<String>(
              value: 'UPI',
              groupValue: app.selectedPaymentMethod.value,
              onChanged: (v) => app.selectedPaymentMethod.value = v ?? 'UPI',
              title: const Text('UPI'),
            ),
            RadioListTile<String>(
              value: 'COD',
              groupValue: app.selectedPaymentMethod.value,
              onChanged: (v) => app.selectedPaymentMethod.value = v ?? 'COD',
              title: const Text('Cash on Delivery'),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                app.placeOrder();
                Get.offAll(() => const AuthGate());
              },
              child: const Text('Place Order'),
            ),
          ],
        ),
      ),
    );
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: const Icon(Icons.support_agent_outlined),
            title: const Text('Help & Support'),
            onTap: () {
              Get.dialog(
                AlertDialog(
                  title: const Text('Customer Care'),
                  content: const Text(
                    'Phone: +91 9876543210\nEmail: support@modernecom.app',
                  ),
                  actions: [
                    TextButton(onPressed: Get.back, child: const Text('Close')),
                  ],
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text('Privacy Policy'),
            onTap: () => Get.to(() => const PrivacyPolicyScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About App'),
            onTap: () {
              Get.dialog(
                AlertDialog(
                  title: const Text('About Modern Ecom'),
                  content: const Text(
                    'App: Modern Ecom\nDeveloper: Your Team\nVersion: 0.1.0',
                  ),
                  actions: [
                    TextButton(onPressed: Get.back, child: const Text('Close')),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy Policy')),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: Text(
          'We collect account details, wishlist, and orders only to improve your '
          'shopping experience. Your data is stored locally on your device and '
          'used only for app features.',
        ),
      ),
    );
  }
}
