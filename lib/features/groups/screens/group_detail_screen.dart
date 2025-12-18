import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cookie_bookie/theme/color_tokens.dart';
import 'package:cookie_bookie/shared/state/user_state.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';
import 'package:cookie_bookie/features/groups/repositories/group_repository.dart';
import 'package:cookie_bookie/features/groups/models/group_models.dart';

class GroupDetailScreen extends StatelessWidget {
  final String groupId;

  const GroupDetailScreen({super.key, required this.groupId});

  @override
  Widget build(BuildContext context) {
    // Watch specific group? Simplification: watch repo and find.
    final repo = context.watch<GroupRepository>();
    final group = repo.getGroup(groupId);

    if (group == null) {
      return const Scaffold(body: Center(child: Text("Group not found")));
    }

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: ColorTokens.surfacePrimary,
        appBar: AppBar(
          title: Text(group.name),
          bottom: const TabBar(
            tabs: [
              Tab(text: "Recipes"),
              Tab(text: "People"),
              Tab(text: "Settings"),
            ],
            labelColor: ColorTokens.inkPrimary,
            unselectedLabelColor: ColorTokens.inkMuted,
            indicatorColor: ColorTokens.accentWarm,
          ),
        ),
        body: TabBarView(
          children: [
            // Recipes Tab
            _buildRecipesTab(context, group),
            // People Tab
            _buildPeopleTab(context, group),
            // Settings Tab
            _buildSettingsTab(context, repo, group),
          ],
        ),
      ),
    );
  }

  Widget _buildRecipesTab(BuildContext context, Group group) {
    // Connect to ShareRepository later. Stub for now.
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.cookie_outlined, size: 64, color: ColorTokens.inkMuted),
          const SizedBox(height: 16),
          Text("No recipes shared yet.", style: TypeTokens.body),
          const SizedBox(height: 8),
          TextButton(onPressed: () {}, child: const Text("Share a recipe"))
        ],
      ),
    );
  }

  Widget _buildPeopleTab(BuildContext context, Group group) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final m in group.members)
          ListTile(
            leading: CircleAvatar(backgroundColor: ColorTokens.surfaceSecondary, child: Text(m.displayName[0])),
            title: Text(m.displayName),
          ),
        const Divider(),
        const ListTile(
          leading: Icon(Icons.person_add_alt_1),
          title: Text("Invite someone"),
        )
      ],
    );
  }

  Widget _buildSettingsTab(BuildContext context, GroupRepository repo, Group group) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          ListTile(
            title: const Text("Leave Group"),
            leading: const Icon(Icons.exit_to_app, color: ColorTokens.feedbackError),
            onTap: () {
               final userId = context.read<UserState>().currentUser?.uid;
               if (userId != null) {
                 repo.leaveGroup(group.id, userId);
               }
               Navigator.pop(context);
            },
            textColor: ColorTokens.feedbackError,
            iconColor: ColorTokens.feedbackError,
          )
        ],
      ),
    );
  }
}
