import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cookie_bookie/theme/color_tokens.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';
import 'package:cookie_bookie/shared/copy_primitives.dart';
import 'package:cookie_bookie/features/recipes/screens/recipe_detail_screen.dart';
import 'package:cookie_bookie/features/recipes/models/recipe.dart';
import 'package:cookie_bookie/features/recipes/repositories/recipe_repository.dart';
import 'package:cookie_bookie/shared/state/user_state.dart';
import 'package:cookie_bookie/shared/widgets/calm_error_widget.dart';
import 'package:cookie_bookie/shared/widgets/primary_button.dart';

class RecipesScreen extends StatefulWidget {
  const RecipesScreen({super.key});

  @override
  State<RecipesScreen> createState() => _RecipesScreenState();
}

class _RecipesScreenState extends State<RecipesScreen> {
  Set<String> _viewFilter = {'all'}; // all, mine, shared

  @override
  Widget build(BuildContext context) {
    // Current User ID
    final userState = context.watch<UserState>();
    if (!userState.isLoggedIn) return const SizedBox();
    
    final userId = userState.currentUser!.uid;
    final repo = context.read<RecipeRepository>();

    return Scaffold(
      backgroundColor: ColorTokens.surfacePrimary,
      appBar: AppBar(
        title: const Text("Recipes"),
        backgroundColor: ColorTokens.surfacePrimary,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'all', label: Text('My Recipes')),
                // Sharing not fully integrated in repo query yet for "All", so simplifying tabs
                // ButtonSegment(value: 'shared', label: Text('Shared')),
              ],
              selected: _viewFilter,
              onSelectionChanged: (val) {}, // No-op as we only have "My Recipes" fully wired for MVP stream
              showSelectedIcon: false,
              style: ButtonStyle(
                 visualDensity: VisualDensity.compact,
                 backgroundColor: MaterialStateProperty.resolveWith((states) {
                   if (states.contains(MaterialState.selected)) return ColorTokens.surfaceSecondary;
                   return Colors.transparent;
                 })
              ),
            ),
          ),
        ),
      ),
      body: StreamBuilder<List<Recipe>>(
        stream: repo.getMyRecipes(userId),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
             return CalmErrorWidget(
               message: "Something went wrong in the kitchen.",
               retryLabel: "Retry Connection",
               onRetry: () => setState((){}), 
             );
          }
          
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          
          final recipes = snapshot.data!;
          
          if (recipes.isEmpty) {
             return Center(
               child: Column(
                 mainAxisAlignment: MainAxisAlignment.center,
                 children: [
                   const Text("No recipes yet.", style: TypeTokens.heading),
                   const SizedBox(height: 8),
                   const Text("Start your collection today.", style: TypeTokens.body),
                   const SizedBox(height: 24),
                   PrimaryButton(
                     label: "Create Recipe", 
                     onPressed: () { 
                       // Navigate to Add (which is a tab, but maybe we can push assembly directly?)
                       // For consistency, better to direct user to 'Add' tab? 
                       // But a direct flow is nice.
                       // We don't have direct access to switch tabs from here easily without a controller.
                       // Stub for now.
                     } 
                   )
                 ],
               )
             );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: recipes.length,
            itemBuilder: (context, index) {
              final r = recipes[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16), 
                  side: const BorderSide(color: ColorTokens.surfaceSecondary)
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  title: Text(r.title, style: TypeTokens.body.copyWith(fontWeight: FontWeight.bold)),
                  subtitle: Text("${r.steps.length} steps • ${r.ingredients.length} ingredients"),
                  trailing: const Icon(Icons.chevron_right, color: ColorTokens.inkMuted),
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(
                      builder: (_) => RecipeDetailScreen(recipeId: r.id, title: r.title)
                    ));
                  },
                ),
              );
            },
          );
        }
      ),
    );
  }
}
