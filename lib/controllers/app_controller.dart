import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;

import '../models/account.dart';
import '../models/order_item.dart';
import '../models/product.dart';
import '../models/saved_address.dart';
import '../models/saved_card.dart';

class AppController extends GetxController {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final cityController = TextEditingController();
  final zipController = TextEditingController();

  final isLoggedIn = false.obs;
  final selectedCategory = 'All'.obs;
  final saveCardForFuture = true.obs;
  final saveAddress = true.obs;
  final selectedPaymentMethod = 'Card'.obs;
  final searchText = ''.obs;
  final wishlistCount = 0.obs;
  final cartUpdateTick = 0.obs;

  final products = <Product>[
    Product(
      id: 'p1',
      name: 'Wireless Headphones',
      category: 'Electronics',
      price: 1999,
      imageEmoji: '🎧',
      subtitle: 'Noise cancellation',
      imageUrls: const [
        'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=800&q=80',
        'https://images.unsplash.com/photo-1484704849700-f032a568e944?w=800&q=80',
        'https://images.unsplash.com/photo-1546435770-a3e426bf472b?w=800&q=80',
      ],
    ),
    Product(
      id: 'p2',
      name: 'Smart Watch',
      category: 'Electronics',
      price: 2599,
      imageEmoji: '⌚',
      subtitle: 'Fitness and calls',
      imageUrls: const [
        'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=800&q=80',
        'https://images.unsplash.com/photo-1524592095514-5f34822b79d2?w=800&q=80',
        'https://images.unsplash.com/photo-1434056886845-d851c564ce87?w=800&q=80',
      ],
    ),
    Product(
      id: 'p3',
      name: 'Cotton T-Shirt',
      category: 'Apparels',
      price: 499,
      imageEmoji: '👕',
      subtitle: 'Comfort fit',
      imageUrls: const [
        'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=800&q=80',
        'https://images.unsplash.com/photo-1576566588028-4147f384df24?w=800&q=80',
        'https://images.unsplash.com/photo-1562157873-818bc7926fa8?w=800&q=80',
      ],
    ),
    Product(
      id: 'p4',
      name: 'Running Shoes',
      category: 'Apparels',
      price: 1499,
      imageEmoji: '👟',
      subtitle: 'All-day support',
      imageUrls: const [
        'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=800&q=80',
        'https://images.unsplash.com/photo-1460353581641-37baddab0fa2?w=800&q=80',
        'https://images.unsplash.com/photo-1600185365926-3a27fb25639f?w=800&q=80',
      ],
    ),
    Product(
      id: 'p5',
      name: 'Organic Apples',
      category: 'Grocery',
      price: 249,
      imageEmoji: '🍎',
      subtitle: 'Fresh from farm',
      imageUrls: const [
        'https://images.unsplash.com/photo-1560806887-1e4cd0b6cbd6?w=800&q=80',
        'https://images.unsplash.com/photo-1619544949817-47818d8e8f0a?w=800&q=80',
        'https://images.unsplash.com/photo-1584308666744-24d5c4745642?w=800&q=80',
      ],
    ),
    Product(
      id: 'p6',
      name: 'Basmati Rice 5kg',
      category: 'Grocery',
      price: 599,
      imageEmoji: '🍚',
      subtitle: 'Premium quality',
      imageUrls: const [
        'https://images.unsplash.com/photo-1586201375761-838ada007e53?w=800&q=80',
        'https://images.unsplash.com/photo-1536304993881-ff6e9eefa2a6?w=800&q=80',
        'https://images.unsplash.com/photo-1596797038530-2c107229634b?w=800&q=80',
      ],
    ),
  ].obs;

  final cartQuantities = <String, int>{}.obs;

  Box<Account> get _accountBox => Hive.box<Account>('accountBox');
  Box<Product> get _wishlistBox => Hive.box<Product>('wishlistBox');
  Box<OrderItem> get _ordersBox => Hive.box<OrderItem>('ordersBox');
  Box<SavedAddress> get _addressesBox => Hive.box<SavedAddress>('addressesBox');
  Box<SavedCard> get _cardsBox => Hive.box<SavedCard>('savedCardsBox');
  Box get _sessionBox => Hive.box('sessionBox');

  List<String> get categories => const [
    'All',
    'Electronics',
    'Apparels',
    'Grocery',
  ];

  /// Parses and validates a raw image URL string for use with [http] clients
  /// and cached image widgets (same [Uri] rules as [http.get] / [http.Request]).
  String? parseProductImageUrl(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    try {
      final uri = Uri.parse(trimmed);
      if (!uri.hasScheme) return null;
      if (!uri.isScheme('http') && !uri.isScheme('https')) return null;
      if (uri.host.isEmpty) return null;
      http.Request('GET', uri);
      return uri.toString();
    } catch (_) {
      return null;
    }
  }

  /// Parsed, safe image URLs for a product (invalid entries dropped).
  List<String> parsedProductImageUrls(Product product) => product.imageUrls
      .map(parseProductImageUrl)
      .whereType<String>()
      .toList();
  List<Product> get wishlist => _wishlistBox.values.toList();
  List<OrderItem> get orders => _ordersBox.values.toList().reversed.toList();
  Account? get currentAccount =>
      _accountBox.isEmpty ? null : _accountBox.getAt(0);

  String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  String? validateEmail(String? value) {
    final requiredError = validateRequired(value, 'Email');
    if (requiredError != null) return requiredError;
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(value!.trim())) {
      return 'Enter a valid email address';
    }
    return null;
  }

  String? validatePhone(String? value) {
    final requiredError = validateRequired(value, 'Phone number');
    if (requiredError != null) return requiredError;
    final digitsOnly = RegExp(r'^\d+$');
    if (!digitsOnly.hasMatch(value!.trim())) {
      return 'Phone number must contain only digits';
    }
    return null;
  }

  String? validatePassword(String? value) {
    final requiredError = validateRequired(value, 'Password');
    if (requiredError != null) return requiredError;
    if (value!.trim().length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  @override
  void onInit() {
    super.onInit();
    final persisted =
        _sessionBox.get('isLoggedIn', defaultValue: false) as bool;
    isLoggedIn.value = persisted && currentAccount != null;
    wishlistCount.value = _wishlistBox.length;
  }

  List<Product> get filteredProducts {
    final keyword = searchText.value.toLowerCase().trim();
    return products.where((p) {
      final inCategory =
          selectedCategory.value == 'All' ||
          p.category == selectedCategory.value;
      final inSearch =
          keyword.isEmpty || p.name.toLowerCase().contains(keyword);
      return inCategory && inSearch;
    }).toList();
  }

  List<Product> get popularProducts {
    final byCategory = selectedCategory.value == 'All'
        ? products
        : products.where((p) => p.category == selectedCategory.value).toList();
    return byCategory.take(4).toList();
  }

  String productDescription(Product product) {
    return switch (product.id) {
      'p1' =>
        'Premium wireless headphones with deep bass, active noise cancellation and 30-hour battery backup.',
      'p2' =>
        'Feature-rich smart watch with heart-rate monitoring, workout tracking, and Bluetooth calling support.',
      'p3' =>
        'Soft cotton t-shirt designed for all-day comfort with breathable fabric and regular fit.',
      'p4' =>
        'Cushioned running shoes with anti-slip sole and lightweight upper for daily training.',
      'p5' =>
        'Fresh and juicy organic apples sourced from trusted farms and packed hygienically.',
      'p6' =>
        'Long-grain premium basmati rice with rich aroma, ideal for biryani and daily meals.',
      _ => 'Top-quality product curated for your everyday needs.',
    };
  }

  String productBrand(Product product) {
    return switch (product.id) {
      'p1' => 'SoundMax',
      'p2' => 'PulseTech',
      'p3' => 'UrbanCotton',
      'p4' => 'RunPro',
      'p5' => 'FarmFresh',
      'p6' => 'RoyalGrain',
      _ => 'Modern Ecom',
    };
  }

  double productRating(Product product) {
    return switch (product.id) {
      'p1' => 4.6,
      'p2' => 4.4,
      'p3' => 4.2,
      'p4' => 4.5,
      'p5' => 4.3,
      'p6' => 4.7,
      _ => 4.0,
    };
  }

  String productDeliveryText(Product product) {
    return switch (product.category) {
      'Grocery' => 'Delivery in 24 hours',
      'Electronics' => 'Delivery in 2-3 days',
      _ => 'Delivery in 3-5 days',
    };
  }

  List<Product> get cartProducts => cartQuantities.keys
      .map((id) => products.firstWhereOrNull((p) => p.id == id))
      .whereType<Product>()
      .toList();

  int get cartItemCount =>
      cartQuantities.values.fold<int>(0, (sum, qty) => sum + qty);

  bool isWishlisted(Product product) => _wishlistBox.containsKey(product.id);

  bool isInCart(Product product) => (cartQuantities[product.id] ?? 0) > 0;

  double get cartTotal {
    double sum = 0;
    for (final p in cartProducts) {
      sum += p.price * (cartQuantities[p.id] ?? 0);
    }
    return sum;
  }

  void signUp() {
    final account = Account(
      name: nameController.text.trim(),
      email: emailController.text.trim(),
      phone: phoneController.text.trim(),
      password: passwordController.text,
    );
    _accountBox
      ..clear()
      ..add(account);
    isLoggedIn.value = true;
    _sessionBox.put('isLoggedIn', true);
  }

  bool login() {
    final account = currentAccount;
    if (account == null) {
      Get.snackbar('No account found', 'Please sign up first.');
      return false;
    }
    if (emailController.text.trim() == account.email &&
        passwordController.text == account.password) {
      isLoggedIn.value = true;
      _sessionBox.put('isLoggedIn', true);
      return true;
    }
    Get.snackbar('Login failed', 'Invalid email or password.');
    return false;
  }

  void logout() {
    isLoggedIn.value = false;
    _sessionBox.put('isLoggedIn', false);
    emailController.clear();
    passwordController.clear();
  }

  void forgotPassword() {
    final account = currentAccount;
    final email = emailController.text.trim();
    if (account != null && account.email == email) {
      Get.snackbar('Password sent', 'Password recovery email sent to $email');
      return;
    }
    Get.snackbar('Email not found', 'No user registered with this email');
  }

  bool updateAccount({
    required String name,
    required String email,
    required String phone,
  }) {
    final account = currentAccount;
    if (account == null) {
      Get.snackbar('No account found', 'Unable to update account details.');
      return false;
    }

    final updated = Account(
      name: name.trim(),
      email: email.trim(),
      phone: phone.trim(),
      password: account.password,
    );

    _accountBox.putAt(0, updated);
    Get.snackbar('Account updated', 'Your profile details were saved.');
    return true;
  }

  void addToCart(Product product) {
    cartQuantities[product.id] = (cartQuantities[product.id] ?? 0) + 1;
    cartQuantities.refresh();
    cartUpdateTick.value++;
    update();
  }

  void decreaseFromCart(Product product) {
    final current = cartQuantities[product.id] ?? 0;
    if (current <= 1) {
      cartQuantities.remove(product.id);
    } else {
      cartQuantities[product.id] = current - 1;
    }
    cartQuantities.refresh();
    cartUpdateTick.value++;
    update();
  }

  void moveToWishlist(Product product) {
    _wishlistBox.put(product.id, product);
    wishlistCount.value = _wishlistBox.length;
    cartQuantities.remove(product.id);
    cartQuantities.refresh();
    cartUpdateTick.value++;
    update();
    Get.snackbar('Wishlist', '${product.name} moved to wishlist');
  }

  void addWishlist(Product product) {
    if (_wishlistBox.containsKey(product.id)) {
      _wishlistBox.delete(product.id);
      wishlistCount.value = _wishlistBox.length;
      Get.snackbar('Wishlist', '${product.name} removed from wishlist');
    } else {
      _wishlistBox.put(product.id, product);
      wishlistCount.value = _wishlistBox.length;
      Get.snackbar('Wishlist', '${product.name} added to wishlist');
    }
    update();
  }

  void removeWishlist(Product product) {
    _wishlistBox.delete(product.id);
    wishlistCount.value = _wishlistBox.length;
    update();
    Get.snackbar('Wishlist', '${product.name} removed from wishlist');
  }

  void placeOrder() {
    for (final p in cartProducts) {
      final qty = cartQuantities[p.id] ?? 0;
      if (qty > 0) {
        _ordersBox.add(
          OrderItem(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            product: p,
            quantity: qty,
            status: 'Delivered',
          ),
        );
      }
    }
    cartQuantities.clear();
    cartQuantities.refresh();
    cartUpdateTick.value++;
    update();
    Get.snackbar('Order placed', 'Your order has been placed successfully.');
  }

  List<SavedAddress> get savedAddresses {
    final list = _addressesBox.values.toList();
    list.sort(
      (a, b) => a.label.toLowerCase().compareTo(b.label.toLowerCase()),
    );
    return list;
  }

  List<SavedCard> get savedCards {
    final list = _cardsBox.values.toList();
    list.sort(
      (a, b) =>
          a.holderName.toLowerCase().compareTo(b.holderName.toLowerCase()),
    );
    return list;
  }

  String savedAddressesSubtitle() =>
      _addressesBox.isEmpty ? 'Tap to add addresses' : '${_addressesBox.length} saved';

  String savedCardsSubtitle() =>
      _cardsBox.isEmpty ? 'Tap to add cards' : '${_cardsBox.length} saved';

  void updateSavedAddress(SavedAddress address) {
    _addressesBox.put(address.id, address);
    update();
  }

  void deleteSavedAddress(String id) {
    _addressesBox.delete(id);
    update();
    Get.snackbar('Address', 'Address removed');
  }

  void upsertSavedCard(SavedCard card) {
    _cardsBox.put(card.id, card);
    update();
  }

  void deleteSavedCard(String id) {
    _cardsBox.delete(id);
    update();
    Get.snackbar('Card', 'Card removed');
  }

  static String newSavedId() =>
      DateTime.now().millisecondsSinceEpoch.toString();

  /// Last 4 digits from card number input (digits only; does not store full PAN).
  static String lastFourFromPanInput(String input) {
    final digits = input.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return '';
    return digits.length <= 4 ? digits : digits.substring(digits.length - 4);
  }
}
