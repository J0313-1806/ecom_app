import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'privacy_policy_screen.dart';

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
                  title: const Text('About App'),
                  content: InkWell(
                    onTap: (){},
                    child: Text(
                    'App: Ecom App\nDeveloper: Shaffaan\nVersion: 0.1.0',
                  ),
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
