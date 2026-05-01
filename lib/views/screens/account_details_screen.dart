import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../controllers/app_controller.dart';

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
                        onPressed: () async {
                          if (!_formKey.currentState!.validate()) return;
                          final isSaved = await app.updateAccount(
                            name: nameController.text,
                            email: emailController.text,
                            phone: phoneController.text,
                          );
                          if (isSaved && mounted) {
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
