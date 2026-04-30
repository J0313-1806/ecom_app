import 'package:flutter/material.dart';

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
