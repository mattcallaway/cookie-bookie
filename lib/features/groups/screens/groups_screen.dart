import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cookie_bookie/theme/color_tokens.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';
import 'package:cookie_bookie/features/groups/repositories/group_repository.dart';
import 'package:cookie_bookie/features/groups/screens/create_group_screen.dart';
import 'package:cookie_bookie/features/groups/screens/group_detail_screen.dart';
import 'package:cookie_bookie/shared/widgets/primary_button.dart';
import 'package:cookie_bookie/shared/widgets/secondary_button.dart';
import 'package:cookie_bookie/shared/state/user_state.dart';

class GroupsScreen extends StatelessWidget {
  const GroupsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Watch repo
    final groupRepo = context.watch<GroupRepository>();
    final myGroups = groupRepo.myGroups;

    return Scaffold(
      backgroundColor: ColorTokens.surfacePrimary,
      appBar: AppBar(
        title: const Text("Groups"),
        backgroundColor: ColorTokens.surfacePrimary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSection("Your groups", true),
            if (myGroups.isEmpty) _buildEmptyState(context)
            else ...myGroups.map((g) => _buildGroupCard(context, g)),

            const SizedBox(height: 32),
            _buildSection("Invites", false),
            // Stub invite
            _buildInviteCard(context),

            const SizedBox(height: 32),
            _buildSection("Discover / Join", false),
            SecondaryButton(
              label: "Join with code",
              onPressed: () => _showJoinDialog(context),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, bool isMain) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(title, style: isMain ? TypeTokens.heading : TypeTokens.label),
    );
  }

  Widget _buildGroupCard(BuildContext context, dynamic group) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: ColorTokens.surfaceElevated,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: ColorTokens.surfaceSecondary),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => GroupDetailScreen(groupId: group.id)),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: ColorTokens.surfaceSecondary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.group, color: ColorTokens.inkSecondary),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(group.name, style: TypeTokens.body.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text("${group.members.length} members", style: TypeTokens.helper),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: ColorTokens.inkMuted),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: ColorTokens.surfaceElevated,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Icon(Icons.people_outline, size: 48, color: ColorTokens.inkMuted),
           const SizedBox(height: 16),
          const Text(
            "No groups yet. If you'd like, you can make one for family or friends.",
            textAlign: TextAlign.center,
            style: TypeTokens.body,
          ),
           const SizedBox(height: 24),
           PrimaryButton(
             label: "Create a group",
             onPressed: () {
               Navigator.push(
                 context,
                 MaterialPageRoute(builder: (_) => const CreateGroupScreen()),
               );
             },
           )
        ],
      ),
    );
  }

  Widget _buildInviteCard(BuildContext context) {
     return Card(
        margin: const EdgeInsets.only(bottom: 12),
        color: ColorTokens.surfaceElevated,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: ColorTokens.surfaceSecondary),
        ),
        child: ListTile(
          leading: const Icon(Icons.mail_outline, color: ColorTokens.accentWarm),
          title: const Text("Cookie Club (Invite)"),
          subtitle: const Text("Invited by Alex"),
          trailing: TextButton(
            onPressed: () {
               final userState = context.read<UserState>();
               if (userState.currentUser != null) {
                 context.read<GroupRepository>().joinGroup("COOKIE", userState.currentUser!.uid, userState.displayName ?? 'Chef');
               }
            }, 
            child: const Text("Join")
          ),
        ),
     );
  }

  void _showJoinDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Join with code"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: "Enter invite code"),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          TextButton(
            onPressed: () {
               final userState = context.read<UserState>();
               if (userState.currentUser != null) {
                  context.read<GroupRepository>().joinGroup(controller.text, userState.currentUser!.uid, userState.displayName ?? 'Chef');
               }
               Navigator.pop(context);
            },
            child: const Text("Join"),
          ),
        ],
      ),
    );
  }
}
