import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'auth_gate.dart';
import 'screens/splash_screen.dart';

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
      initialRoute: '/',
      getPages: [
        GetPage<void>(name: '/', page: () => const SplashScreen()),
        GetPage<void>(name: '/home', page: () => const AuthGate()),
      ],
    );
  }
}
