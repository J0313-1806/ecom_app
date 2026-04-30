// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(AccountAdapter());
  Hive.registerAdapter(ProductAdapter());
  Hive.registerAdapter(OrderItemAdapter());
  await Hive.openBox<Account>('accountBox');
  await Hive.openBox<Product>('wishlistBox');
  await Hive.openBox<OrderItem>('ordersBox');

  Get.put(AppController());
  runApp(const EcommerceApp());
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
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
          NavigationDestination(icon: Icon(Icons.shopping_cart_outlined), label: 'Cart'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), label: 'Settings'),
        ],
      ),
    );
  }
}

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

  final products = <Product>[
    Product(
      id: 'p1',
      name: 'Wireless Headphones',
      category: 'Electronics',
      price: 1999,
      imageEmoji: '🎧',
      subtitle: 'Noise cancellation',
    ),
    Product(
      id: 'p2',
      name: 'Smart Watch',
      category: 'Electronics',
      price: 2599,
      imageEmoji: '⌚',
      subtitle: 'Fitness and calls',
    ),
    Product(
      id: 'p3',
      name: 'Cotton T-Shirt',
      category: 'Apparels',
      price: 499,
      imageEmoji: '👕',
      subtitle: 'Comfort fit',
    ),
    Product(
      id: 'p4',
      name: 'Running Shoes',
      category: 'Apparels',
      price: 1499,
      imageEmoji: '👟',
      subtitle: 'All-day support',
    ),
    Product(
      id: 'p5',
      name: 'Organic Apples',
      category: 'Grocery',
      price: 249,
      imageEmoji: '🍎',
      subtitle: 'Fresh from farm',
    ),
    Product(
      id: 'p6',
      name: 'Basmati Rice 5kg',
      category: 'Grocery',
      price: 599,
      imageEmoji: '🍚',
      subtitle: 'Premium quality',
    ),
  ].obs;

  final cartQuantities = <String, int>{}.obs;

  Box<Account> get _accountBox => Hive.box<Account>('accountBox');
  Box<Product> get _wishlistBox => Hive.box<Product>('wishlistBox');
  Box<OrderItem> get _ordersBox => Hive.box<OrderItem>('ordersBox');

  List<String> get categories => const ['All', 'Electronics', 'Apparels', 'Grocery'];
  List<Product> get wishlist => _wishlistBox.values.toList();
  List<OrderItem> get orders => _ordersBox.values.toList().reversed.toList();
  Account? get currentAccount =>
      _accountBox.isEmpty ? null : _accountBox.getAt(0);

  List<Product> get filteredProducts {
    final keyword = searchText.value.toLowerCase().trim();
    return products.where((p) {
      final inCategory = selectedCategory.value == 'All' ||
          p.category == selectedCategory.value;
      final inSearch = keyword.isEmpty || p.name.toLowerCase().contains(keyword);
      return inCategory && inSearch;
    }).toList();
  }

  List<Product> get cartProducts => cartQuantities.keys
      .map((id) => products.firstWhereOrNull((p) => p.id == id))
      .whereType<Product>()
      .toList();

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
    Get.offAll(() => const AuthGate());
  }

  void login() {
    final account = currentAccount;
    if (account == null) {
      Get.snackbar('No account found', 'Please sign up first.');
      return;
    }
    if (emailController.text.trim() == account.email &&
        passwordController.text == account.password) {
      isLoggedIn.value = true;
      Get.offAll(() => const AuthGate());
      return;
    }
    Get.snackbar('Login failed', 'Invalid email or password.');
  }

  void logout() {
    isLoggedIn.value = false;
    emailController.clear();
    passwordController.clear();
    Get.offAll(() => const AuthGate());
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

  void addToCart(Product product) {
    cartQuantities[product.id] = (cartQuantities[product.id] ?? 0) + 1;
    cartQuantities.refresh();
  }

  void decreaseFromCart(Product product) {
    final current = cartQuantities[product.id] ?? 0;
    if (current <= 1) {
      cartQuantities.remove(product.id);
    } else {
      cartQuantities[product.id] = current - 1;
    }
    cartQuantities.refresh();
  }

  void moveToWishlist(Product product) {
    _wishlistBox.put(product.id, product);
    cartQuantities.remove(product.id);
    cartQuantities.refresh();
    Get.snackbar('Wishlist', '${product.name} moved to wishlist');
  }

  void addWishlist(Product product) {
    _wishlistBox.put(product.id, product);
    Get.snackbar('Wishlist', '${product.name} added to wishlist');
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
    Get.offAll(() => const AuthGate());
    Get.snackbar('Order placed', 'Your order has been placed successfully.');
  }
}

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = Get.find<AppController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: app.emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: app.passwordController,
              obscureText: true,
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
              onPressed: app.login,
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

class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = Get.find<AppController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Sign up')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: app.nameController,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: app.emailController,
            decoration: const InputDecoration(labelText: 'Email'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: app.phoneController,
            decoration: const InputDecoration(labelText: 'Phone Number'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: app.passwordController,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Password'),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: app.signUp, child: const Text('Create Account')),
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
    return Obx(
      () => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SearchBar(
            hintText: 'Search products...',
            onChanged: (value) => app.searchText.value = value,
            leading: const Icon(Icons.search),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: app.categories
                .map(
                  (cat) => ChoiceChip(
                    label: Text(cat),
                    selected: app.selectedCategory.value == cat,
                    onSelected: (_) => app.selectedCategory.value = cat,
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.indigo.shade100,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Text(
              'Mega Sale Week\nUp to 60% off on top brands',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Popular Products', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          SizedBox(
            height: 180,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemBuilder: (_, i) => ProductCard(product: app.products[i], horizontal: true),
              separatorBuilder: (_, index) => const SizedBox(width: 10),
              itemCount: app.products.length.clamp(0, 4),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Cheap Deals', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          ...app.filteredProducts.map((p) => ProductCard(product: p)),
          const SizedBox(height: 16),
          const Text('Recommended for You', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          ...app.filteredProducts.reversed.map((p) => ProductCard(product: p)),
        ],
      ),
    );
  }
}

class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product, this.horizontal = false});

  final Product product;
  final bool horizontal;

  @override
  Widget build(BuildContext context) {
    final app = Get.find<AppController>();
    return Card(
      child: InkWell(
        onTap: () => Get.to(() => ProductDetailsScreen(product: product)),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: horizontal ? 220 : null,
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(product.imageEmoji, style: const TextStyle(fontSize: 30)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text(product.subtitle),
                    Text('Rs ${product.price.toStringAsFixed(0)}'),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => app.addToCart(product),
                icon: const Icon(Icons.add_shopping_cart_outlined),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProductDetailsScreen extends StatelessWidget {
  const ProductDetailsScreen({super.key, required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    final app = Get.find<AppController>();
    return Scaffold(
      appBar: AppBar(title: Text(product.name)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Text(product.imageEmoji, style: const TextStyle(fontSize: 80))),
            const SizedBox(height: 10),
            Text(product.name, style: Theme.of(context).textTheme.headlineSmall),
            Text(product.subtitle),
            const SizedBox(height: 8),
            Text('Rs ${product.price.toStringAsFixed(0)}', style: const TextStyle(fontSize: 22)),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => app.addWishlist(product),
                    child: const Text('Add to Wishlist'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => app.addToCart(product),
                    child: const Text('Add to Cart'),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = Get.find<AppController>();
    return ListView(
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
          onPressed: app.logout,
          child: const Text('Logout'),
        ),
      ],
    );
  }
}

class AccountDetailsScreen extends StatelessWidget {
  const AccountDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final account = Get.find<AppController>().currentAccount;
    return Scaffold(
      appBar: AppBar(title: const Text('Account Details')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: account == null
            ? const Text('No account found.')
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Name: ${account.name}'),
                  Text('Email: ${account.email}'),
                  Text('Phone: ${account.phone}'),
                ],
              ),
      ),
    );
  }
}

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = Get.find<AppController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Wishlist')),
      body: Obx(
        () {
          final items = app.wishlist;
          if (items.isEmpty) return const Center(child: Text('No wishlist items.'));
          return ListView(
            children: items.map((p) => ProductCard(product: p)).toList(),
          );
        },
      ),
    );
  }
}

class PastOrdersScreen extends StatelessWidget {
  const PastOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = Get.find<AppController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Past Orders')),
      body: Obx(() {
        final list = app.orders;
        if (list.isEmpty) return const Center(child: Text('No past orders yet.'));
        return ListView.builder(
          itemCount: list.length,
          itemBuilder: (_, index) {
            final o = list[index];
            return Card(
              margin: const EdgeInsets.all(12),
              child: ListTile(
                leading: GestureDetector(
                  onTap: () => Get.to(() => ProductDetailsScreen(product: o.product)),
                  child: CircleAvatar(child: Text(o.product.imageEmoji)),
                ),
                title: Text(o.product.name),
                subtitle: Text('Qty: ${o.quantity} • ${o.status}'),
                trailing: Wrap(
                  spacing: 8,
                  children: [
                    TextButton(
                      onPressed: () => Get.find<AppController>().addToCart(o.product),
                      child: const Text('Buy Again'),
                    ),
                    TextButton(
                      onPressed: () => Get.to(() => SupportRequestScreen(order: o)),
                      child: const Text('Support'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      }),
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
                    onPressed: () => Get.snackbar('Request sent', 'Replacement initiated'),
                    child: const Text('Replace'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Get.snackbar('Request sent', 'Return initiated'),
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
        if (items.isEmpty) return const Center(child: Text('Your cart is empty.'));
        return Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: items.length,
                itemBuilder: (_, index) {
                  final p = items[index];
                  final qty = app.cartQuantities[p.id] ?? 0;
                  return Card(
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
                                onPressed: () => app.decreaseFromCart(p),
                                icon: const Icon(Icons.remove_circle_outline),
                              ),
                              Text('$qty'),
                              IconButton(
                                onPressed: () => app.addToCart(p),
                                icon: const Icon(Icons.add_circle_outline),
                              ),
                            ],
                          ),
                          TextButton(
                            onPressed: () => app.moveToWishlist(p),
                            child: const Text('Save to Wishlist'),
                          ),
                        ],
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
                    child: Text('Proceed to Buy • Rs ${app.cartTotal.toStringAsFixed(0)}'),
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
          TextField(controller: app.addressController, decoration: const InputDecoration(labelText: 'Address line')),
          const SizedBox(height: 8),
          TextField(controller: app.cityController, decoration: const InputDecoration(labelText: 'City')),
          const SizedBox(height: 8),
          TextField(controller: app.zipController, decoration: const InputDecoration(labelText: 'Zip Code')),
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
              TextField(controller: cardNumberController, decoration: const InputDecoration(labelText: 'Card Number')),
              const SizedBox(height: 8),
              TextField(controller: cardNameController, decoration: const InputDecoration(labelText: 'Name on Card')),
              const SizedBox(height: 8),
              TextField(controller: cardExpiryController, decoration: const InputDecoration(labelText: 'Expiry Date')),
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
            FilledButton(onPressed: app.placeOrder, child: const Text('Place Order')),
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
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ListTile(
          leading: const Icon(Icons.support_agent_outlined),
          title: const Text('Help & Support'),
          onTap: () {
            Get.dialog(
              AlertDialog(
                title: const Text('Customer Care'),
                content: const Text('Phone: +91 9876543210\nEmail: support@modernecom.app'),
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
                content: const Text('App: Modern Ecom\nDeveloper: Your Team\nVersion: 0.1.0'),
                actions: [
                  TextButton(onPressed: Get.back, child: const Text('Close')),
                ],
              ),
            );
          },
        ),
      ],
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
          'We collect account details, wishlist, and orders only to improve your shopping '
          'experience. Your data is stored locally on your device and used only for app features.',
        ),
      ),
    );
  }
}

@HiveType(typeId: 1)
class Account {
  Account({
    required this.name,
    required this.email,
    required this.phone,
    required this.password,
  });

  @HiveField(0)
  String name;
  @HiveField(1)
  String email;
  @HiveField(2)
  String phone;
  @HiveField(3)
  String password;
}

@HiveType(typeId: 2)
class Product {
  Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.imageEmoji,
    required this.subtitle,
  });

  @HiveField(0)
  String id;
  @HiveField(1)
  String name;
  @HiveField(2)
  String category;
  @HiveField(3)
  double price;
  @HiveField(4)
  String imageEmoji;
  @HiveField(5)
  String subtitle;
}

@HiveType(typeId: 3)
class OrderItem {
  OrderItem({
    required this.id,
    required this.product,
    required this.quantity,
    required this.status,
  });

  @HiveField(0)
  String id;
  @HiveField(1)
  Product product;
  @HiveField(2)
  int quantity;
  @HiveField(3)
  String status;
}

class AccountAdapter extends TypeAdapter<Account> {
  @override
  final int typeId = 1;

  @override
  Account read(BinaryReader reader) {
    final fields = <int, dynamic>{
      for (int i = 0, n = reader.readByte(); i < n; i++) reader.readByte(): reader.read(),
    };
    return Account(
      name: fields[0] as String,
      email: fields[1] as String,
      phone: fields[2] as String,
      password: fields[3] as String,
    );
  }

  @override
  void write(BinaryWriter writer, Account obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.name)
      ..writeByte(1)
      ..write(obj.email)
      ..writeByte(2)
      ..write(obj.phone)
      ..writeByte(3)
      ..write(obj.password);
  }
}

class ProductAdapter extends TypeAdapter<Product> {
  @override
  final int typeId = 2;

  @override
  Product read(BinaryReader reader) {
    final fields = <int, dynamic>{
      for (int i = 0, n = reader.readByte(); i < n; i++) reader.readByte(): reader.read(),
    };
    return Product(
      id: fields[0] as String,
      name: fields[1] as String,
      category: fields[2] as String,
      price: fields[3] as double,
      imageEmoji: fields[4] as String,
      subtitle: fields[5] as String,
    );
  }

  @override
  void write(BinaryWriter writer, Product obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.category)
      ..writeByte(3)
      ..write(obj.price)
      ..writeByte(4)
      ..write(obj.imageEmoji)
      ..writeByte(5)
      ..write(obj.subtitle);
  }
}

class OrderItemAdapter extends TypeAdapter<OrderItem> {
  @override
  final int typeId = 3;

  @override
  OrderItem read(BinaryReader reader) {
    final fields = <int, dynamic>{
      for (int i = 0, n = reader.readByte(); i < n; i++) reader.readByte(): reader.read(),
    };
    return OrderItem(
      id: fields[0] as String,
      product: fields[1] as Product,
      quantity: fields[2] as int,
      status: fields[3] as String,
    );
  }

  @override
  void write(BinaryWriter writer, OrderItem obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.product)
      ..writeByte(2)
      ..write(obj.quantity)
      ..writeByte(3)
      ..write(obj.status);
  }
}
