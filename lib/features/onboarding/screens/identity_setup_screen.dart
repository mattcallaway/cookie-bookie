import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cookie_bookie/shared/state/user_state.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';
import 'package:cookie_bookie/shared/widgets/primary_button.dart';
import 'package:cookie_bookie/shared/widgets/secondary_button.dart';

class IdentitySetupScreen extends StatefulWidget {
  const IdentitySetupScreen({super.key});

  @override
  State<IdentitySetupScreen> createState() => _IdentitySetupScreenState();
}

class _IdentitySetupScreenState extends State<IdentitySetupScreen> {
  String? _selectedPronoun;
  final List<String> _options = [
    "She / Her", "He / Him", "They / Them", "Any pronouns", "No pronouns", "Prefer not to say"
  ];

  void _finish() {
    context.read<UserState>().setIdentity(pronouns: _selectedPronoun);
    context.read<UserState>().completeOnboarding();
    // No explicit push; state change will trigger AppWrapper
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 40),
              const Text(
                "How should we refer to you?",
                style: TypeTokens.heading,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              const Text(
                "Totally optional. This helps us personalize the app.",
                style: TypeTokens.body,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              ..._options.map((p) => RadioListTile<String>(
                title: Text(p, style: TypeTokens.body),
                value: p,
                groupValue: _selectedPronoun,
                onChanged: (val) => setState(() => _selectedPronoun = val),
                contentPadding: EdgeInsets.zero,
              )),
              const Spacer(),
              PrimaryButton(
                label: "All Set",
                onPressed: _finish,
              ),
              const SizedBox(height: 16),
              SecondaryButton(
                label: "Skip for now",
                onPressed: _finish,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
