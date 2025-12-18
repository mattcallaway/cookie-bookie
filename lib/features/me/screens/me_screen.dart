import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cookie_bookie/theme/color_tokens.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';
import 'package:cookie_bookie/shared/state/user_state.dart';
import 'package:cookie_bookie/features/me/widgets/kitchen_corner_widget.dart';
import 'package:cookie_bookie/features/export/screens/export_options_sheet.dart';
import 'package:cookie_bookie/shared/widgets/avatar_display.dart';

class MeScreen extends StatelessWidget {
  const MeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userState = context.watch<UserState>();
    
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
      child: Column(
        children: [
          // Profile Header
          if (userState.avatarConfig.isNotEmpty)
            AvatarDisplay(config: userState.avatarConfig, size: 140)
          else
            const Icon(Icons.face_outlined, size: 64, color: ColorTokens.inkMuted),
          
          const SizedBox(height: 24),
          Text(userState.displayName ?? "Chef", style: TypeTokens.heading),
          
           if (userState.pronouns != null && userState.pronouns != "No pronouns") ...[
            const SizedBox(height: 8),
            Text(userState.pronouns!, style: TypeTokens.label),
          ],
          
          const SizedBox(height: 32),
          
          // Kitchen Corner (Gamification)
          const KitchenCornerWidget(),
          
          const SizedBox(height: 48),
          
          // Data & Privacy
          _buildSectionHeader("Data & Privacy"),
          ListTile(
            leading: const Icon(Icons.download_outlined),
            title: const Text("Export my data"),
            subtitle: const Text("Your recipes are yours. Export anytime."),
            onTap: () => _showExportSheet(context),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            tileColor: ColorTokens.surfaceSecondary,
          ),
          
          const SizedBox(height: 48),
          
          // Account Actions
          OutlinedButton(
            onPressed: () => context.read<UserState>().logout(),
            child: const Text("Log Out"),
          ),
        ],
      ),
    );
  }
  
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Align(
         alignment: Alignment.centerLeft,
         child: Text(title, style: TypeTokens.label.copyWith(color: ColorTokens.inkMuted)),
      ),
    );
  }

  void _showExportSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const ExportOptionsSheet(),
    );
  }
}
