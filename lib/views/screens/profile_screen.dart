import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/app_controller.dart';
import 'account_details_screen.dart';
import 'past_orders_screen.dart';
import 'saved_addresses_screen.dart';
import 'saved_cards_screen.dart';
import 'wishlist_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: GetBuilder<AppController>(
        builder: (app) => ListView(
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
            ListTile(
              leading: const Icon(Icons.location_on_outlined),
              title: const Text('Saved Addresses'),
              subtitle: Text(app.savedAddressesSubtitle()),
              onTap: () => Get.to(() => const SavedAddressesScreen()),
            ),
            ListTile(
              leading: const Icon(Icons.credit_card_outlined),
              title: const Text('Saved Cards'),
              subtitle: Text(app.savedCardsSubtitle()),
              onTap: () => Get.to(() => const SavedCardsScreen()),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () async {
                await app.logout();
                Get.offAllNamed<void>('/home');
              },
              child: const Text('Logout'),
            ),
          ],
        ),
      ),
    );
  }
}
