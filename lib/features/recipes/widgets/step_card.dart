import 'package:flutter/material.dart';
import 'package:cookie_bookie/theme/color_tokens.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';
import 'package:cookie_bookie/features/recipes/models/recipe_draft.dart';

class StepCard extends StatelessWidget {
  final int index;
  final StepDraft step;
  final List<IngredientDraft> ingredients;
  final ValueChanged<String> onChanged;
  final VoidCallback onDelete;
  final Function() onEditHeat;
  final Function() onEditTime;
  final Function() onEditPrep;
  final Function() onEditOutputs;

  const StepCard({
    super.key,
    required this.index,
    required this.step,
    required this.ingredients,
    required this.onChanged,
    required this.onDelete,
    required this.onEditHeat,
    required this.onEditTime,
    required this.onEditPrep,
    required this.onEditOutputs,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
       shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: ColorTokens.surfaceSecondary),
      ),
      color: ColorTokens.surfaceElevated,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: ColorTokens.surfaceSecondary,
                    shape: BoxShape.circle,
                  ),
                  child: Text("${index + 1}", style: TypeTokens.label),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: TextEditingController(text: step.text)..selection = TextSelection.fromPosition(TextPosition(offset: step.text.length)),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: "Describe this step...",
                      hintStyle: TextStyle(color: ColorTokens.inkMuted),
                      isDense: true,
                    ),
                    style: TypeTokens.body,
                    maxLines: null,
                    onChanged: onChanged,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: ColorTokens.inkMuted, size: 20),
                  onPressed: onDelete,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            // Helpers Display
            if (step.heat != null || step.timer != null || step.prep != null || step.outputs.isNotEmpty) ...[
               const SizedBox(height: 8),
               SingleChildScrollView(
                 scrollDirection: Axis.horizontal,
                 child: Row(
                   children: [
                     const SizedBox(width: 36), // Align with text
                     
                     // Heat
                     if (step.heat != null)
                      _buildPill(Icons.local_fire_department, _getHeatSummary(step.heat!), onEditHeat),

                     // Time
                     if (step.timer != null)
                      _buildPill(Icons.timer, step.timer!.summary, onEditTime),

                     // Prep
                     if (step.prep != null)
                        _buildPill(Icons.kitchen, _getPrepSummary(step.prep!), onEditPrep),

                     // Outputs
                     if (step.outputs.isNotEmpty)
                        _buildPill(
                           Icons.output, 
                           "Makes: ${step.outputs.join(', ')}", 
                           onEditOutputs
                        ),
                   ],
                 ),
               )
            ]
          ],
        ),
      ),
    );
  }

  String _getHeatSummary(HeatData heat) {
    String base = heat.summary; // "Roast • 400°F"
    
    // Add applied items
    final List<String> targets = [];
    
    // Resolve ingredient names
    for (final id in heat.appliesToIngredients) {
      final ing = ingredients.entries.firstWhere((e) => e.value.id == id, orElse: () => MapEntry(-1, IngredientDraft(text: '?'))).value;
      if (ing.text.isNotEmpty) targets.add(ing.text);
    }
    targets.addAll(heat.appliesToOutputs.map((o) => o.output));
    targets.addAll(heat.appliesToCustom);
    
    if (targets.isNotEmpty) {
      return "${targets.join(', ')} ($base)";
    }
    return base;
  }

  String _getPrepSummary(PrepData prep) {
    // Reconstruct summary with resolved names
    final act = prep.isCustomAction ? (prep.actionCustom ?? "Prep") : (prep.action ?? "Prep");
    
    final targets = <String>[];
    for (final id in prep.appliesToIngredients) {
      final ing = ingredients.firstWhere((i) => i.id == id, orElse: () => IngredientDraft(text: '?'));
      if (ing.text.isNotEmpty) targets.add(ing.text);
    }
    targets.addAll(prep.appliesToOutputs.map((o) => o.output));
    targets.addAll(prep.appliesToCustom);
    
    // Fallback legacy
    if (targets.isEmpty && ((prep.isCustomIngredient && prep.ingredientCustom != null) || (!prep.isCustomIngredient && prep.ingredientId != null))) {
       if (prep.isCustomIngredient) {
         targets.add(prep.ingredientCustom!);
       } else {
         final ing = ingredients.firstWhere((i) => i.id == prep.ingredientId, orElse: () => IngredientDraft(text: '?'));
         targets.add(ing.text);
       }
    }

    final targetStr = targets.isNotEmpty ? targets.join(", ") : "item";
    
    String detailsText = "";
    if (prep.details.containsKey('size')) detailsText += " (${prep.details['size']})";
    if (prep.details.containsKey('endpoint')) detailsText += " ${prep.details['endpoint']}";

    return "$act $targetStr$detailsText";
  }

  Widget _buildPill(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: ColorTokens.surfaceSecondary,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: ColorTokens.strokeLight),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: ColorTokens.inkSecondary),
            const SizedBox(width: 6),
            Flexible(child: Text(label, style: TypeTokens.helper.copyWith(fontWeight: FontWeight.bold, color: ColorTokens.inkPrimary), maxLines: 1, overflow: TextOverflow.ellipsis)),
          ],
        ),
      ),
    );
  }
}
// Helper extension for list.asMap().entries since IngredientDraft list doesn't have ID map
extension ListToMap<T> on List<T> {
  Iterable<MapEntry<int, T>> get entries => asMap().entries;
}
