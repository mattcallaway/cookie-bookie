
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cookie_bookie/theme/color_tokens.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';
import 'package:cookie_bookie/features/auth/repositories/auth_repository.dart';
import 'package:cookie_bookie/shared/widgets/primary_button.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendResetLink() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      setState(() => _errorMessage = "Please enter your email.");
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await context.read<AuthRepository>().sendPasswordResetEmail(email);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Reset link sent! Check your email."),
            backgroundColor: ColorTokens.feedbackAffirmation,
          ),
        );
        Navigator.pop(context); // Go back to login
      }
    } catch (e) {
      if (mounted) {
        setState(() => _errorMessage = _formatError(e));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _formatError(dynamic e) {
    final msg = e.toString();
    if (msg.contains('invalid-email')) return "That email doesn't look right.";
    if (msg.contains('user-not-found')) return "We couldn't find an account with that email.";
    return "Something went wrong. Please try again.";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorTokens.surfacePrimary,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const BackButton(color: ColorTokens.inkPrimary),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text("Reset Password", style: TypeTokens.heading),
              const SizedBox(height: 8),
              const Text("Enter your email and we'll send you a link to get back in.", style: TypeTokens.body),
              const SizedBox(height: 32),
              
              // Email Field
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: "Email",
                  hintText: "chef@example.com",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  errorText: _errorMessage,
                ),
                enabled: !_isLoading,
              ),
              
              const SizedBox(height: 24),
              
              PrimaryButton(
                label: _isLoading ? "Sending..." : "Send Reset Link",
                onPressed: _isLoading ? null : _sendResetLink,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
