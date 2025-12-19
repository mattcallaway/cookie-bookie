import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cookie_bookie/theme/color_tokens.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';
import 'package:cookie_bookie/features/sharing/repositories/share_repository.dart';
import 'package:cookie_bookie/features/sharing/widgets/share_sheet.dart';
import 'package:cookie_bookie/features/groups/models/group_models.dart'; // ShareGrant
import 'package:cookie_bookie/features/feedback/widgets/note_card.dart';
import 'package:cookie_bookie/shared/widgets/primary_button.dart';
import 'package:cookie_bookie/features/recipes/models/recipe.dart';
import 'package:cookie_bookie/features/recipes/repositories/recipe_repository.dart';

class RecipeDetailScreen extends StatelessWidget {
  final String recipeId;
  final String title;

  const RecipeDetailScreen({super.key, required this.recipeId, required this.title});

  @override
  Widget build(BuildContext context) {
    final repo = context.read<RecipeRepository>();
    final shareRepo = context.watch<ShareRepository>();

    return Scaffold(
      backgroundColor: ColorTokens.surfacePrimary,
      appBar: AppBar(
        title: Text(title),
        elevation: 0,
        backgroundColor: ColorTokens.surfacePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () => _showShareSheet(context),
          )
        ],
      ),
      body: FutureBuilder<Recipe?>(
        future: repo.getRecipe(recipeId),
        builder: (context, snapshot) {
           if (!snapshot.hasData) {
             return const Center(child: CircularProgressIndicator());
           }
           final recipe = snapshot.data!;
           
           return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Placeholder Image (Keep for now)
                Container(
                  height: 200,
                  decoration: BoxDecoration(
                    color: ColorTokens.surfaceSecondary,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(Icons.cookie_outlined, size: 64, color: ColorTokens.inkMuted),
                ),
                const SizedBox(height: 24),
                
                // Ingredients
                const Text("Ingredients", style: TypeTokens.heading),
                const SizedBox(height: 8),
                if (recipe.ingredients.isEmpty)
                   const Text("No ingredients listed.", style: TypeTokens.helper)
                else
                   ...recipe.ingredients.map((i) => Padding(
                     padding: const EdgeInsets.only(bottom: 4),
                     child: Text("• ${i['text']}", style: TypeTokens.body),
                   )),
                
                const SizedBox(height: 32),
                
                 // Steps
                const Text("Steps", style: TypeTokens.heading),
                const SizedBox(height: 8),
                if (recipe.steps.isEmpty)
                   const Text("No steps listed.", style: TypeTokens.helper)
                else
                   ...recipe.steps.asMap().entries.map((entry) => Padding(
                     padding: const EdgeInsets.only(bottom: 12),
                     child: Row(
                       crossAxisAlignment: CrossAxisAlignment.start,
                       children: [
                         Text("${entry.key + 1}. ", style: TypeTokens.body.copyWith(fontWeight: FontWeight.bold)),
                         Expanded(child: Text(entry.value['text'] ?? '', style: TypeTokens.body)),
                       ],
                     ),
                   )),

                const SizedBox(height: 32),
                const Divider(),
                const SizedBox(height: 16),
                
                // "Shared with" Panel
                StreamBuilder<List<ShareGrant>>(
                  stream: shareRepo.getGrantsForRecipe(recipeId),
                  builder: (context, snapshot) {
                     final grants = snapshot.data ?? [];
                     return Column(
                       children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text("Shared with", style: TypeTokens.heading),
                            if (grants.isNotEmpty)
                              TextButton(onPressed: () => _showShareSheet(context), child: const Text("Add"))
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (grants.isEmpty)
                          const Text("Private to you.", style: TypeTokens.helper)
                        else
                          ...grants.map((grant) => ListTile( // ... existing grant logic
                            contentPadding: EdgeInsets.zero,
                            leading: CircleAvatar(
                              backgroundColor: ColorTokens.surfaceSecondary,
                              child: Icon(grant.targetType.index == 1 ? Icons.group : Icons.person, size: 16),
                            ),
                            title: Text(grant.targetId), 
                            subtitle: Text(grant.role.toString().split('.').last),
                             trailing: TextButton(
                              onPressed: () {
                                 shareRepo.revokeAccess(grant.id);
                                 ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Access removed.")));
                              },
                              child: const Text("Remove", style: TextStyle(color: ColorTokens.feedbackError)),
                            ),
                          )),
                       ],
                     );
                  }
                ),
                  
                const SizedBox(height: 32),
                const Divider(),
                const SizedBox(height: 16),
                const Text("Kitchen Cred", style: TypeTokens.heading),
                const SizedBox(height: 8),
                const Text("No feedback yet.", style: TypeTokens.helper),
              ],
            ),
          );
        }
      ),
    );
  }

  void _showShareSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ShareSheet(recipeId: recipeId),
    );
  }
}
