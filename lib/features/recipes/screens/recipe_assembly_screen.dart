import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cookie_bookie/theme/color_tokens.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';
import 'package:cookie_bookie/shared/copy_primitives.dart';
import 'package:cookie_bookie/features/recipes/controllers/recipe_draft_controller.dart';
import 'package:cookie_bookie/features/recipes/widgets/ingredient_card.dart';
import 'package:cookie_bookie/features/recipes/widgets/step_card.dart';
import 'package:cookie_bookie/features/recipes/widgets/step_helper_tray.dart';
import 'package:cookie_bookie/features/recipes/widgets/cook_settings_zone.dart';
import 'package:cookie_bookie/features/recipes/widgets/quick_add_bar.dart';
import 'package:cookie_bookie/features/recipes/widgets/first_time_cook_sheet.dart';
import 'package:cookie_bookie/features/recipes/screens/cook_preview_screen.dart';

class RecipeAssemblyScreen extends StatefulWidget {
  const RecipeAssemblyScreen({super.key});

  @override
  State<RecipeAssemblyScreen> createState() => _RecipeAssemblyScreenState();
}

class _RecipeAssemblyScreenState extends State<RecipeAssemblyScreen> {
  @override
  Widget build(BuildContext context) {
    // Controller is provided by the navigator push route or parent
    final controller = context.watch<RecipeDraftController>();
    final draft = controller.draft;

    return Scaffold(
      backgroundColor: ColorTokens.surfacePrimary,
      appBar: AppBar(
        title: Text(controller.saveStatus == SaveStatus.saving ? "Saving..." : "Draft", 
          style: TypeTokens.label.copyWith(fontWeight: FontWeight.normal)),
        actions: [
          IconButton(
            icon: const Icon(Icons.undo),
            onPressed: controller.canUndo ? controller.undo : null,
          ),
          TextButton(
            onPressed: () {
               Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChangeNotifierProvider.value(
                    value: controller, 
                    child: const CookPreviewScreen()
                  )
                ),
              );
            },
            child: const Text("Preview"),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 80),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Title
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: TextField(
                controller: TextEditingController(text: draft.title)..selection = TextSelection.fromPosition(TextPosition(offset: draft.title.length)),
                style: TypeTokens.heading.copyWith(fontSize: 32),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText: "Recipe Title",
                  hintStyle: TextStyle(color: ColorTokens.inkMuted),
                ),
                onChanged: controller.updateTitle,
              ),
            ),
            
            // Ingredients Zone
            _buildSectionHeader("Ingredients"),
             Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ReorderableListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: draft.ingredients.length,
                onReorder: controller.reorderIngredients,
                proxyDecorator: (child, index, animation) => 
                     Material(elevation: 4, color: Colors.transparent, child: child),
                itemBuilder: (context, i) => KeyedSubtree(
                  key: ValueKey(draft.ingredients[i].id),
                  child: IngredientCard(
                    text: draft.ingredients[i].text,
                    onChanged: (val) => controller.updateIngredient(i, val),
                    onDelete: () => _deleteIngredient(context, controller, i),
                  ),
                ),
              ),
            ),
             Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: QuickAddBar(
                hint: "Add ingredient (paste list OK)",
                onSubmitted: (val) => controller.addIngredient(text: val),
                onPaste: () {}, // Stub: Paste logic would go here accessing Clipboard
              ),
            ),


            const SizedBox(height: 24),
            
            // Steps Zone
            _buildSectionHeader("Steps"),
             Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ReorderableListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: draft.steps.length,
                onReorder: controller.reorderSteps,
                proxyDecorator: (child, index, animation) => 
                     Material(elevation: 4, color: Colors.transparent, child: child),
                itemBuilder: (context, i) => KeyedSubtree(
                  key: ValueKey(draft.steps[i].id),
                  child: Column(
                       children: [
                         StepCard(
                           index: i,
                           step: draft.steps[i],
                           onChanged: (val) => controller.updateStep(i, val),
                           onDelete: () => _deleteStep(context, controller, i),
                           onUpdateHelpers: (temp, time, prep) {}, 
                         ),
                         // Simplification: Keeping tray visible for active step or based on logic would be better
                         // For now, always visible to allow easy adding.
                         StepHelperTray(
                           onAddHelper: (type) {
                             if (type == 'heat') controller.addHelper(i, temp: "Medium Heat");
                             if (type == 'time') controller.addHelper(i, time: "10 min");
                             if (type == 'prep') controller.addHelper(i, prep: "Chop");
                           }
                         ),
                         const SizedBox(height: 16),
                       ],
                     ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: QuickAddBar(
                hint: "Add step (paste list OK)",
                onSubmitted: (val) => controller.addStep(text: val),
              ),
            ),
            
            const SizedBox(height: 24),

            // Settings Zone
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: CookSettingsZone(
                draft: draft,
                onServingsChanged: controller.updateServings,
                onOvenTempChanged: (v) {}, // Stub
                onTimeChanged: (v) {}, // Stub
                onSensitivityChanged: controller.updateSensitivity,
                onNotesChanged: controller.updateNotes,
              ),
            ),
            
            const SizedBox(height: 16),
            
            // First Time Cook Check
            Center(
              child: TextButton.icon(
                onPressed: () {
                   showModalBottomSheet(
                     context: context,
                     backgroundColor: Colors.transparent,
                     builder: (_) => FirstTimeCookSheet(
                       onAddOvenTemp: () {}, // Logic to add helper or note
                       onAddTimeHint: () {},
                       onAddWatchOut: () {},
                     ),
                   );
                },
                icon: const Icon(Icons.check_circle_outline, color: ColorTokens.accentWarm),
                label: const Text("Make this easier for a first-timer?"),
              ),
            ),

            const SizedBox(height: 32),
            
            // Save/Done (Though autosave handles it)
            Center(
              child: Text(CopyPrimitives.saved, style: TypeTokens.reassurance),
            )
          ],
        ),
      ),
    );
  }

  void _deleteIngredient(BuildContext context, RecipeDraftController controller, int index) {
      controller.removeIngredient(index);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Ingredient removed"),
          action: SnackBarAction(label: "Undo", onPressed: controller.undo),
        )
      );
  }

  void _deleteStep(BuildContext context, RecipeDraftController controller, int index) {
      controller.removeStep(index);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Step removed"),
          action: SnackBarAction(label: "Undo", onPressed: controller.undo),
        )
      );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Text(title, style: TypeTokens.heading.copyWith(fontSize: 20)),
    );
  }
}
