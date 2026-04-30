import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/app_controller.dart';
import 'screens/cart_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/settings_screen.dart';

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
