import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cookie_bookie/shared/state/user_state.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';
import 'package:cookie_bookie/shared/widgets/primary_button.dart';
import 'package:cookie_bookie/features/onboarding/screens/avatar_setup_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  void _onSignup() {
    // Stub logic
    context.read<UserState>().signup(_emailController.text, _passwordController.text);
    
    // Navigate to Avatar Setup in the Onboarding flow
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AvatarSetupScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Create Account")),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              "Let's get you set up.",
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
              label: "Create Account",
              onPressed: _onSignup,
            ),
          ],
        ),
      ),
    );
  }
}
