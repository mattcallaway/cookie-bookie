import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cookie_bookie/shared/state/user_state.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';
import 'package:cookie_bookie/shared/widgets/primary_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  void _onLogin() {
    context.read<UserState>().login(_emailController.text, _passwordController.text);
    // UserState listener in AppWrapper will handle routing to Home since isFirstRun is likely false for returning users
    // But for this flow, we might assume they are "returning" so we just pop back or let the state change trigger the switch.
    // However, since WelcomeScreen is outside the AppWrapper logic (conceptually), we need to close these screens.
    // Actually, AppWrapper replaces the whole tree. So we don't need to pop if wrapper rebuilds.
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Log In")),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
             const Text(
              "Welcome back.",
              style: TypeTokens.heading,
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: "Email"),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Password"),
            ),
            const SizedBox(height: 32),
            PrimaryButton(
              label: "Log In",
              onPressed: _onLogin,
            ),
          ],
        ),
      ),
    );
  }
}
