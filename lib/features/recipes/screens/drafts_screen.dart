import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cookie_bookie/theme/color_tokens.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';
import 'package:cookie_bookie/features/recipes/repositories/recipe_repository.dart';
import 'package:cookie_bookie/features/auth/repositories/auth_repository.dart';
import 'package:cookie_bookie/features/recipes/screens/recipe_assembly_screen.dart';
import 'package:cookie_bookie/features/recipes/controllers/recipe_draft_controller.dart';
import 'package:cookie_bookie/features/recipes/models/recipe.dart';
import 'package:cookie_bookie/features/recipes/models/recipe_draft.dart';

class DraftsScreen extends StatelessWidget {
  const DraftsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = context.read<AuthRepository>().user?.uid;
    if (userId == null) return const Scaffold(body: Center(child: Text("Please login")));

    return Scaffold(
      backgroundColor: ColorTokens.surfacePrimary,
      appBar: AppBar(
        title: Text("My Drafts", style: TypeTokens.label),
        backgroundColor: ColorTokens.surfacePrimary,
        elevation: 0,
        iconTheme: const IconThemeData(color: ColorTokens.inkPrimary),
      ),
      body: StreamBuilder<List<Recipe>>(
        stream: context.read<RecipeRepository>().getDrafts(userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          final drafts = snapshot.data ?? [];
          
          if (drafts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.edit_note_outlined, size: 64, color: ColorTokens.inkMuted),
                  const SizedBox(height: 16),
                  Text("No drafts yet", style: TypeTokens.subhead.copyWith(color: ColorTokens.inkMuted)),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: drafts.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final draft = drafts[index];
              return Dismissible(
                key: ValueKey(draft.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  color: ColorTokens.feedbackDestructive,
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                confirmDismiss: (_) async {
                  return await showDialog<bool>(
                    context: context, 
                    builder: (c) => AlertDialog(
                      title: const Text("Delete Draft?"),
                      content: const Text("This action cannot be undone."),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text("Cancel")),
                        TextButton(
                           style: TextButton.styleFrom(foregroundColor: ColorTokens.feedbackDestructive),
                           onPressed: () => Navigator.pop(c, true), 
                           child: const Text("Delete")
                        ),
                      ],
                    )
                  );
                },
                onDismissed: (_) {
                  context.read<RecipeRepository>().deleteRecipe(draft.id);
                },
                child: _buildDraftCard(context, draft),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildDraftCard(BuildContext context, Recipe recipe) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ChangeNotifierProvider(
              create: (_) => RecipeDraftController(initialDraft: RecipeDraft.fromRecipe(recipe)),
              child: const RecipeAssemblyScreen(),
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
           color: ColorTokens.surfaceSecondary,
           borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 48, height: 48,
              decoration: BoxDecoration(
                color: ColorTokens.surfacePrimary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.edit, color: ColorTokens.brandPrimary),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(recipe.title.isEmpty ? "Untitled Draft" : recipe.title, style: TypeTokens.subhead),
                  Text("Last edited: ${_formatDate(recipe.updatedAt)}", 
                     style: TypeTokens.detail.copyWith(color: ColorTokens.inkMuted)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: ColorTokens.inkMuted),
          ],
        ),
      ),
    );
  }
  
  String _formatDate(DateTime dt) {
    return "${dt.month}/${dt.day} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}";
  }
}
