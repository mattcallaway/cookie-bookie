import 'package:flutter/material.dart';
import 'package:cookie_bookie/theme/color_tokens.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';
import 'package:cookie_bookie/features/recipes/models/recipe_draft.dart';

class StepCard extends StatelessWidget {
  final int index;
  final StepDraft step;
  final ValueChanged<String> onChanged;
  final VoidCallback onDelete;
  final Function(String?, String?, String?) onUpdateHelpers;

  const StepCard({
    super.key,
    required this.index,
    required this.step,
    required this.onChanged,
    required this.onDelete,
    required this.onUpdateHelpers,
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
            if (step.heatLevel != null || step.timerDuration != null || step.prepAction != null) ...[
               const SizedBox(height: 8),
               Row(
                 children: [
                   const SizedBox(width: 36), // Align with text
                   if (step.heatLevel != null) _buildChip(Icons.local_fire_department, step.heatLevel!),
                   if (step.timerDuration != null) _buildChip(Icons.timer, step.timerDuration!), 
                   if (step.prepAction != null) _buildChip(Icons.cut, step.prepAction!),
                 ],
               )
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildChip(IconData icon, String label) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: ColorTokens.surfaceSecondary,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: ColorTokens.inkSecondary),
          const SizedBox(width: 4),
          Text(label, style: TypeTokens.helper),
        ],
      ),
    );
  }
}
