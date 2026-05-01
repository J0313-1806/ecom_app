import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/app_controller.dart';
import 'forgot_password_screen.dart';
import 'signup_screen.dart';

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
                onPressed: () async {
                  if (!_formKey.currentState!.validate()) return;
                  if (await app.login()) {
                    if (!context.mounted) return;
                    Get.offAllNamed<void>('/home');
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
