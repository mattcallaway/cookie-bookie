import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cookie_bookie/shared/state/user_state.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';
import 'package:cookie_bookie/theme/color_tokens.dart';
import 'package:cookie_bookie/shared/widgets/primary_button.dart';
import 'package:cookie_bookie/shared/widgets/secondary_button.dart';
import 'package:cookie_bookie/shared/widgets/avatar_display.dart';
import 'package:cookie_bookie/features/onboarding/logic/avatar_generator.dart';
import 'package:cookie_bookie/features/onboarding/screens/identity_setup_screen.dart';

class AvatarSetupScreen extends StatefulWidget {
  const AvatarSetupScreen({super.key});

  @override
  State<AvatarSetupScreen> createState() => _AvatarSetupScreenState();
}

class _AvatarSetupScreenState extends State<AvatarSetupScreen> {
  Map<String, dynamic> _currentConfig = AvatarGenerator.generateRandom();

  void _randomize() {
    setState(() {
      _currentConfig = AvatarGenerator.generateRandom();
    });
  }

  void _autoSaveAndNext() {
    context.read<UserState>().setAvatarConfig(_currentConfig);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const IdentitySetupScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              const SizedBox(height: 40),
              const Text(
                "Meet your kitchen helper.",
                style: TypeTokens.heading,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              const Text(
                "Here's a little character to represent you.\nIt's just for fun — you can change it anytime.",
                style: TypeTokens.body,
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              AvatarDisplay(config: _currentConfig, size: 180),
              const SizedBox(height: 24),
              SecondaryButton(
                label: "Shuffle",
                onPressed: _randomize,
              ),
              const Spacer(),
              PrimaryButton(
                label: "Looks Good",
                onPressed: _autoSaveAndNext,
              ),
              const SizedBox(height: 16),
              // "Customize" would go here as a secondary flow, skipping for MVP/speed per instructions
            ],
          ),
        ),
      ),
    );
  }
}
