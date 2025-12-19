import 'package:flutter/material.dart';
import 'package:cookie_bookie/theme/color_tokens.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';
import 'package:cookie_bookie/features/recipes/models/recipe_draft.dart';

class StepCard extends StatelessWidget {
  final int index;
  final StepDraft step;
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
            if (step.heatLevel != null || step.timerDuration != null || step.prepAction != null || step.outputs.isNotEmpty) ...[
               const SizedBox(height: 8),
               SingleChildScrollView(
                 scrollDirection: Axis.horizontal,
                 child: Row(
                   children: [
                     const SizedBox(width: 36), // Align with text
                     
                     // Heat
                     if (step.heatLevel != null)
                      _buildPill(Icons.local_fire_department, step.heatLevel!, onEditHeat),

                     // Time
                     if (step.timerDuration != null)
                      _buildPill(Icons.timer, step.timerDuration!, onEditTime),

                     // Prep
                     if (step.prep?.summary != null)
                        _buildPill(Icons.kitchen, step.prep!.summary, onEditPrep)
                     else if (step.prepAction != null) // Legacy
                        _buildPill(Icons.kitchen, step.prepAction!, onEditPrep),

                     // Outputs
                     if (step.outputs.isNotEmpty)
                        _buildPill(
                           Icons.output, 
                           "Output: ${step.outputs.join(', ')}", 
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
