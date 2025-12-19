
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cookie_bookie/theme/color_tokens.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';
import 'package:cookie_bookie/shared/state/user_state.dart';
import 'package:cookie_bookie/features/avatar/models/avatar_config.dart';
import 'package:cookie_bookie/features/avatar/rendering/avatar_widget.dart';
import 'package:cookie_bookie/features/avatar/screens/avatar_customizer_sheet.dart';
import 'package:cookie_bookie/shared/widgets/primary_button.dart';
import 'package:cookie_bookie/app/scaffold_shell.dart';

class AvatarSetupScreen extends StatefulWidget {
  const AvatarSetupScreen({super.key});

  @override
  State<AvatarSetupScreen> createState() => _AvatarSetupScreenState();
}

class _AvatarSetupScreenState extends State<AvatarSetupScreen> {
  late AvatarConfig _currentConfig;

  @override
  void initState() {
    super.initState();
    _currentConfig = context.read<UserState>().avatarConfig;
  }

  void _shuffle() {
    setState(() {
      _currentConfig = AvatarConfig.random();
    });
  }

  void _openEditor() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AvatarEditorSheet(
        initialConfig: _currentConfig,
        onChanged: (newConfig) {
          setState(() => _currentConfig = newConfig);
        },
      ),
    );
  }

  void _finish() {
    context.read<UserState>().updateAvatar(_currentConfig);
    // Mark onboarding complete if needed, or navigate
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ScaffoldShell()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorTokens.surfacePrimary,
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(),
            // Greeting
            const Text("Design your chef!", style: TypeTokens.heading, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            const Text("Here’s a little character to represent you.\nJust for fun — change it anytime.", 
              style: TypeTokens.body, textAlign: TextAlign.center),
            
            const Spacer(),
            
            // Avatar Preview
            Center(
              child: AvatarWidget(
                config: _currentConfig,
                width: 250,
                height: 375,
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Randomize
            TextButton.icon(
              onPressed: _shuffle,
              icon: const Icon(Icons.shuffle, color: ColorTokens.inkMuted),
              label: const Text("Shuffle Style", style: TextStyle(color: ColorTokens.inkMuted)),
            ),

            const Spacer(flex: 2),

            // Actions
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _openEditor,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: const BorderSide(color: ColorTokens.inkMuted),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                      ),
                      child: const Text("Customize", style: TextStyle(color: ColorTokens.inkPrimary)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: PrimaryButton(
                      label: "Looks Good",
                      onPressed: _finish,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
