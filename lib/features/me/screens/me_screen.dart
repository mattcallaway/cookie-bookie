import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cookie_bookie/theme/color_tokens.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';
import 'package:cookie_bookie/shared/state/user_state.dart';
import 'package:cookie_bookie/features/me/widgets/kitchen_corner_widget.dart';
import 'package:cookie_bookie/shared/widgets/avatar_display.dart';

class MeScreen extends StatelessWidget {
  const MeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userState = context.watch<UserState>();
    
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (userState.avatarConfig.isNotEmpty)
            AvatarDisplay(config: userState.avatarConfig, size: 140)
          else
            const Icon(Icons.face_outlined, size: 64, color: ColorTokens.inkMuted),
          
          const SizedBox(height: 24),
          const Text("Me", style: TypeTokens.heading),
          
           if (userState.pronouns != null && userState.pronouns != "No pronouns") ...[
            const SizedBox(height: 8),
            Text(userState.pronouns!, style: TypeTokens.label),
          ],
          
          const SizedBox(height: 32),
          OutlinedButton(
            onPressed: () {
              // Sign out stub
              context.read<UserState>().logout(); // Does not reset IsFirstRun in stub though?
            },
            child: const Text("Edit Profile"),
          ),
          const SizedBox(height: 16),
          // Helper to reset onboarding for demo
          TextButton(
            onPressed: () {
               // Reset everything for demo purposes since logout stub might be incomplete
               // Re-triggering welcome screen requires isFirstRun = true
               // Ideally we'd expose a "Reset" method on UserState
                // But since I can't easily change UserState interface without another call, I'll rely on app restart or just implement logout properly in UserState if I could edit it.
                // Wait, I *can* edit UserState. I'll just use the button above which calls logout.
                // Let's modify UserState.logout to reset isFirstRun to true for DEMO PURPOSES as "Log out" usually puts you back to login, but "Reset Demo" puts you back to Welcome check.
               context.read<UserState>().logout(); 
            },
            child: const Text("Log Out (Reset Demo)", style: TextStyle(color: ColorTokens.inkMuted)),
          ),
        ],
      ),
    );
  }
}
