import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cookie_bookie/shared/state/user_state.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';
import 'package:cookie_bookie/shared/widgets/primary_button.dart';
import 'package:cookie_bookie/features/avatar/screens/avatar_setup_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;

  Future<void> _onSignup() async {
    setState(() => _isLoading = true);
    
    try {
      await context.read<UserState>().signup(_emailController.text, _passwordController.text);
      if (!mounted) return;
      // Success! 
      // Do NOT push AvatarSetup manually. AppWrapper will detect isFirstRun and show AvatarSetupScreen at root.
      // We just need to pop this screen to reveal the root.
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Signup Failed: $e")),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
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
              enabled: !_isLoading,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Password"),
              enabled: !_isLoading,
            ),
            const SizedBox(height: 32),
            PrimaryButton(
              label: _isLoading ? "Creating..." : "Create Account",
              onPressed: _isLoading ? null : _onSignup,
            ),
          ],
        ),
      ),
    );
  }
}
