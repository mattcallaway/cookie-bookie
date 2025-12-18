import 'package:flutter/material.dart';
import 'package:cookie_bookie/theme/color_tokens.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';
import 'package:cookie_bookie/shared/copy_primitives.dart';
import 'package:cookie_bookie/features/recipes/screens/recipe_detail_screen.dart';

class RecipesScreen extends StatelessWidget {
  const RecipesScreen({super.key});

  @override
  Widget build(BuildContext context) {
  @override
  Widget build(BuildContext context) {
    // Mock Recipe List
    final recipes = [
      {'id': '1', 'title': 'Grandma\'s Cookies', 'owner': 'me'},
      {'id': '2', 'title': 'Vegan Brownies', 'owner': 'other'}, 
    ];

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
                ButtonSegment(value: 'all', label: Text('All')),
                ButtonSegment(value: 'mine', label: Text('Mine')),
                ButtonSegment(value: 'shared', label: Text('Shared')),
              ],
              selected: const {'all'},
              onSelectionChanged: (val) {}, // Stub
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
      body: ListView.builder(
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
              title: Text(r['title']!),
              subtitle: Text(r['owner'] == 'me' ? 'Yours' : 'Shared by Friend'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(context, MaterialPageRoute(
                  builder: (_) => RecipeDetailScreen(recipeId: r['id']!, title: r['title']!)
                ));
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        child: const Icon(Icons.add),
      ),
    );
  }
}
