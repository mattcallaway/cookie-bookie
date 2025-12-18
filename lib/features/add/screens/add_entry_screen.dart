import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cookie_bookie/theme/color_tokens.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';
import 'package:cookie_bookie/shared/copy_primitives.dart';
import 'package:cookie_bookie/features/recipes/screens/recipe_assembly_screen.dart';
import 'package:cookie_bookie/features/recipes/controllers/recipe_draft_controller.dart';

class AddEntryScreen extends StatelessWidget {
  const AddEntryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.add_a_photo_outlined, size: 64, color: ColorTokens.inkMuted),
          const SizedBox(height: 24),
          const Text("Add New", style: TypeTokens.heading),
          const SizedBox(height: 8),
          const Text(
            CopyPrimitives.inviteGeneral,
            style: TypeTokens.body,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          FilledButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ChangeNotifierProvider(
                    create: (_) => RecipeDraftController(),
                    child: const RecipeAssemblyScreen(),
                  ),
                ),
              );
            },
            icon: const Icon(Icons.edit_note),
            label: const Text("Type it in (Draft)"),
          ),
        ],
      ),
    );
  }
}
