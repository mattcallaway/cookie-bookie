import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cookie_bookie/theme/color_tokens.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';
import 'package:cookie_bookie/shared/widgets/primary_button.dart';
import 'package:cookie_bookie/features/groups/repositories/group_repository.dart';
import 'package:cookie_bookie/features/sharing/repositories/share_repository.dart';
import 'package:cookie_bookie/features/groups/models/group_models.dart';

class ShareSheet extends StatefulWidget {
  final String recipeId;

  const ShareSheet({super.key, required this.recipeId});

  @override
  State<ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends State<ShareSheet> {
  ShareRole _selectedRole = ShareRole.contributor;
  final Set<String> _selectedTargets = {}; // Group or User IDs

  @override
  Widget build(BuildContext context) {
    final groups = context.watch<GroupRepository>().myGroups;

    return Container(
      decoration: const BoxDecoration(
        color: ColorTokens.surfacePrimary,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text("Share this recipe", style: TypeTokens.heading),
          const SizedBox(height: 16),
          
          Flexible(
             child: SingleChildScrollView(
               child: Column(
                 crossAxisAlignment: CrossAxisAlignment.start,
                 children: [
                   const Text("Share with a group", style: TypeTokens.label),
                   const SizedBox(height: 8),
                   if (groups.isEmpty)
                     const Padding(
                       padding: EdgeInsets.symmetric(vertical: 8),
                       child: Text("No groups yet.", style: TypeTokens.helper),
                     )
                   else
                     ...groups.map((g) => CheckboxListTile(
                         title: Text(g.name),
                         value: _selectedTargets.contains(g.id),
                         onChanged: (val) {
                           setState(() {
                             if (val == true) _selectedTargets.add(g.id);
                             else _selectedTargets.remove(g.id);
                           });
                         }
                     )),
                   
                   const SizedBox(height: 24),
                   const Text("Permission", style: TypeTokens.label),
                   const SizedBox(height: 8),
                   DropdownButtonFormField<ShareRole>(
                     value: _selectedRole,
                     decoration: const InputDecoration(border: OutlineInputBorder()),
                     items: const [
                       DropdownMenuItem(value: ShareRole.viewer, child: Text("Viewer (Can cook)")),
                       DropdownMenuItem(value: ShareRole.contributor, child: Text("Contributor (Add notes)")),
                       DropdownMenuItem(value: ShareRole.editor, child: Text("Editor (Suggest edits)")),
                     ],
                     onChanged: (v) => setState(() => _selectedRole = v!),
                   ),
                   const SizedBox(height: 8),
                   const Text("Nothing changes unless the owner approves it.", style: TypeTokens.helper),
                 ],
               ),
             ),
          ),
          
          const SizedBox(height: 24),
          PrimaryButton(
            text: "Share",
            onPressed: _selectedTargets.isEmpty ? null : () {
               final repo = context.read<ShareRepository>();
               for (final targetId in _selectedTargets) {
                 repo.shareRecipe(
                   recipeId: widget.recipeId, 
                   sharedBy: 'me', // Stub
                   targetType: ShareTargetType.group, 
                   targetId: targetId, 
                   role: _selectedRole,
                 );
               }
               Navigator.pop(context);
               ScaffoldMessenger.of(context).showSnackBar(
                 const SnackBar(content: Text("Shared. You can change this anytime."))
               );
            },
          )
        ],
      ),
    );
  }
}
