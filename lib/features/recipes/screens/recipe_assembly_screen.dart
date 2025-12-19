import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cookie_bookie/theme/color_tokens.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';
import 'package:cookie_bookie/shared/copy_primitives.dart';
import 'package:cookie_bookie/features/recipes/models/recipe_draft.dart';
import 'package:cookie_bookie/features/recipes/controllers/recipe_draft_controller.dart';
import 'package:cookie_bookie/features/recipes/widgets/ingredient_card.dart';
import 'package:cookie_bookie/features/recipes/widgets/step_card.dart';
import 'package:cookie_bookie/features/recipes/widgets/step_helper_tray.dart';
import 'package:cookie_bookie/features/recipes/widgets/cook_settings_zone.dart';
import 'package:cookie_bookie/features/recipes/widgets/quick_add_bar.dart';
import 'package:cookie_bookie/features/recipes/widgets/first_time_cook_sheet.dart';
import 'package:cookie_bookie/features/recipes/screens/cook_preview_screen.dart';
import 'package:cookie_bookie/features/recipes/widgets/pickers/heat_picker_sheet.dart';
import 'package:cookie_bookie/features/recipes/widgets/pickers/time_picker_sheet.dart';
import 'package:cookie_bookie/features/recipes/widgets/pickers/prep_picker_sheet.dart';
import 'package:cookie_bookie/features/organization/widgets/category_picker_sheet.dart';
import 'package:cookie_bookie/features/organization/widgets/tag_picker_sheet.dart';
import 'package:cookie_bookie/features/organization/models/vocab_models.dart';
import 'package:cookie_bookie/features/organization/widgets/organization_card.dart';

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

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;
        
        if (controller.hasUnsavedChanges) {
           final shouldPop = await showDialog<bool>(
             context: context,
             builder: (c) => AlertDialog(
               title: const Text("Unsaved changes"),
               content: const Text("You have unsaved changes. Discard them?"),
               actions: [
                 TextButton(child: const Text("Cancel"), onPressed: () => Navigator.pop(c, false)),
                 TextButton(child: const Text("Discard", style: TextStyle(color: ColorTokens.feedbackDestructive)), 
                   onPressed: () => Navigator.pop(c, true)),
                 TextButton(child: const Text("Save Draft"), onPressed: () async {
                    // Try auto save on exit? Or just save semantics
                    Navigator.pop(c, false);
                    final success = await controller.saveDraft();
                    if (success && context.mounted) Navigator.pop(context);
                 }),
               ],
             )
           );
           if (shouldPop == true && context.mounted) {
             Navigator.pop(context);
           }
        } else {
          Navigator.pop(context);
        }
      },
      child: Scaffold(
      backgroundColor: ColorTokens.surfacePrimary,
      appBar: AppBar(
        title: Text(controller.saveStatus == SaveStatus.saving ? "Saving..." : (draft.isDraft ? "Draft" : "Editing"), 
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

          // Finish Button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: ColorTokens.brandPrimary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              onPressed: controller.saveStatus == SaveStatus.saving ? null : () async {
                 final success = await controller.publish();
                 if (success && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Recipe published!"), backgroundColor: ColorTokens.feedbackAffirmation)
                    );
                    Navigator.pop(context);
                 } else if (context.mounted) {
                   // Error handled in validate/publish, mainly validation error showing
                   final err = controller.validate();
                   if (err != null) {
                     ScaffoldMessenger.of(context).showSnackBar(
                       SnackBar(content: Text(err), backgroundColor: ColorTokens.feedbackDestructive)
                     );
                   }
                 }
              },
              child: controller.saveStatus == SaveStatus.saving 
                 ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) 
                 : const Text("Finish"),
            ),
          ),
          
          // More Menu
          PopupMenuButton<String>(
            onSelected: (val) async {
              if (val == 'save_draft') {
                 final success = await controller.saveDraft();
                 if (success && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Draft saved"), backgroundColor: ColorTokens.feedbackAffirmation)
                    );
                 }
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'save_draft', child: Text("Save as Draft")),
            ],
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
            
            
            const SizedBox(height: 24),

            const SizedBox(height: 24),

            // 2. Ingredients
            _buildInputSection(
              title: "Ingredients",
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ReorderableListView.builder(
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
                  
                  // Manual Add Row Button
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () => controller.addIngredient(),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text("Add Another Ingredient Row"),
                        style: TextButton.styleFrom(
                          foregroundColor: ColorTokens.inkSecondary,
                        ),
                      ),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: QuickAddBar(
                      hint: "Bulk add (paste list)",
                      onSubmitted: (val) => controller.addIngredient(text: val),
                      onPaste: () {},
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // 3. Instructions
            _buildInputSection(
              title: "Instructions",
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ReorderableListView.builder(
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
                               ingredients: draft.ingredients,
                               onChanged: (val) => controller.updateStep(i, val),
                               onDelete: () => _deleteStep(context, controller, i),
                               onEditHeat: () => _showHeatPicker(context, controller, i),
                               onEditTime: () => _showTimePicker(context, controller, i),
                               onEditPrep: () => _showPrepPicker(context, controller, i),
                               onEditOutputs: () => _showOutputPicker(context, controller, i),
                             ),
                             StepHelperTray(
                               onAddHelper: (type) {
                                 if (type == 'heat') _showHeatPicker(context, controller, i);
                                 if (type == 'time') _showTimePicker(context, controller, i);
                                 if (type == 'prep') _showPrepPicker(context, controller, i);
                                 if (type == 'combine') _showPrepPicker(context, controller, i, initialAction: 'Combine');
                                 if (type == 'output') _showOutputPicker(context, controller, i);
                               }
                             ),
                             const SizedBox(height: 16),
                           ],
                         ),
                    ),
                  ),
                  
                  // Manual Add Row Button
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () => controller.addStep(),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text("Add Another Step Row"),
                        style: TextButton.styleFrom(
                          foregroundColor: ColorTokens.inkSecondary,
                        ),
                      ),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: QuickAddBar(
                      hint: "Bulk add (paste list)",
                      onSubmitted: (val) => controller.addStep(text: val),
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),

            // Organization Card (Collapsible)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: OrganizationCard(
                categories: draft.categories,
                tags: draft.tags,
                onEditCategories: () => _showCategoryPicker(context, controller),
                onEditTags: () => _showTagPicker(context, controller),
              ),
            ),

            const SizedBox(height: 32),

            // 4. Cook Settings
            _buildInputSection(
              title: "Cook Settings",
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
                       onAddOvenTemp: () {},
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
            
            // Feedback Request Button (New)
            Center(
              child: OutlinedButton.icon(
                onPressed: () {
                   // Stub for Feedback Request
                   ScaffoldMessenger.of(context).showSnackBar(
                     const SnackBar(content: Text("Feedback request sent to group! (Stub)"))
                   );
                },
                icon: const Icon(Icons.comment_outlined),
                label: const Text("Ask group for feedback"),
                style: OutlinedButton.styleFrom(
                  foregroundColor: ColorTokens.brandPrimary,
                  side: const BorderSide(color: ColorTokens.brandPrimary),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
            ),

            const SizedBox(height: 32),
            
            // Save/Done
            Center(
              child: Text(CopyPrimitives.saved, style: TypeTokens.reassurance),
            )
          ],
        ), // Column
      ), // SingleChildScrollView
      ), // Scaffold
    ); // PopScope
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

  void _showHeatPicker(BuildContext context, RecipeDraftController controller, int index) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => HeatPickerSheet(
        initialData: controller.draft.steps[index].heat,
        ingredients: controller.draft.ingredients,
        steps: controller.draft.steps,
        stepIndex: index,
        onSave: (data) {
          controller.updateStepHeat(index, data);
          Navigator.pop(context);
        },
      ),
    );
  }

  void _showTimePicker(BuildContext context, RecipeDraftController controller, int index) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => TimePickerSheet(
        initialData: controller.draft.steps[index].timer,
        onSave: (data) {
          controller.updateStepTime(index, data);
          Navigator.pop(context);
        },
      ),
    );
  }

  void _showPrepPicker(BuildContext context, RecipeDraftController controller, int index, {String? initialAction}) {
    PrepData? data = controller.draft.steps[index].prep;
    if (data == null && initialAction != null) {
      data = PrepData(action: initialAction);
    }
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PrepPickerSheet(
        initialData: data,
        ingredients: controller.draft.ingredients,
        steps: controller.draft.steps,
        stepIndex: index,
        onSave: (newData) {
          controller.updateStepPrep(index, newData);
          Navigator.pop(context);
        },
      ),
    );
  }

  void _showCategoryPicker(BuildContext context, RecipeDraftController controller) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CategoryPickerSheet(
        selected: controller.draft.categories,
        groupId: null, // TODO: Pass group context if available
        onSave: (cats) {
          controller.updateCategories(cats);
          Navigator.pop(context);
        },
      ),
    );
  }
  
  Widget _buildInputSection({required String title, required Widget child}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(title),
        child,
      ],
    );
  }

  void _showTagPicker(BuildContext context, RecipeDraftController controller) {
     showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => TagPickerSheet(
        selected: controller.draft.tags,
        groupId: null, // TODO: Pass group context if available
        onSave: (tags) {
          controller.updateTags(tags);
          Navigator.pop(context);
        },
      ),
    );
  }

  void _showOutputPicker(BuildContext context, RecipeDraftController controller, int index) {
     // Simple dialog for editing outputs (comma separated for MVP speed)
     final current = controller.draft.steps[index].outputs.join(", ");
     final textCtrl = TextEditingController(text: current);
     
     showDialog(
       context: context,
       builder: (ctx) => AlertDialog(
         title: const Text("Edit Outputs"),
         content: Column(
           mainAxisSize: MainAxisSize.min,
           children: [
             const Text("What does this step produce? (e.g. 'chopped onions', 'dough')"),
             TextField(
               controller: textCtrl,
               decoration: const InputDecoration(hintText: "Separate multiple with commas"),
             ),
           ],
         ),
         actions: [
           TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
           TextButton(onPressed: () {
              final val = textCtrl.text;
              final list = val.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
              controller.updateStepOutputs(index, list);
              Navigator.pop(ctx);
           }, child: const Text("Save")),
         ],
       )
     );
  }
}
