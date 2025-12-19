import 'package:flutter/material.dart';
import 'package:cookie_bookie/theme/color_tokens.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';
import 'package:cookie_bookie/shared/widgets/primary_button.dart';
import 'package:cookie_bookie/shared/widgets/secondary_button.dart';
import 'package:cookie_bookie/features/auth/screens/signup_screen.dart';
import 'package:cookie_bookie/features/auth/screens/login_screen.dart';
import 'package:provider/provider.dart';
import 'package:cookie_bookie/shared/state/user_state.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              const Icon(Icons.cookie_outlined, size: 80, color: ColorTokens.accentWarm),
              const SizedBox(height: 24),
              const Text(
                "Cookie Bookie",
                style: TypeTokens.heading,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              const Text(
                "A place to keep the recipes you care about —\nand share them with people you trust.",
                style: TypeTokens.body,
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              PrimaryButton(
                label: "Continue with Email",
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const SignupScreen()),
                  );
                },
              ),
              const SizedBox(height: 16),
              SecondaryButton(
                label: "Log In",
                onPressed: () {
                   Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const LoginScreen()),
                  );
                },
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () {
                    // Bypass network entirely for dev/testing
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Entering Offline Dev Mode...")));
                    context.read<UserState>().loginDevMode();
                },
                child: const Text("Enter Offline Mode", style: TextStyle(color: ColorTokens.inkMuted)),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
