import 'package:flutter/material.dart';
import 'package:cookie_bookie/theme/color_tokens.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';
import 'package:cookie_bookie/features/recipes/models/recipe_draft.dart';

class CookSettingsZone extends StatelessWidget {
  final RecipeDraft draft;
  final ValueChanged<int> onServingsChanged;
  final ValueChanged<String> onOvenTempChanged;
  final ValueChanged<String> onTimeChanged;
  final ValueChanged<String> onSensitivityChanged;
  final Function(String) onNotesChanged;

  const CookSettingsZone({
    super.key,
    required this.draft,
    required this.onServingsChanged,
    required this.onOvenTempChanged,
    required this.onTimeChanged,
    required this.onSensitivityChanged,
    required this.onNotesChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ColorTokens.surfaceElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ColorTokens.surfaceSecondary),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Kitchen Settings", style: TypeTokens.label),
          const SizedBox(height: 16),
          
          // Servings
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Servings", style: TypeTokens.body),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline, color: ColorTokens.accentWarm),
                    onPressed: () => onServingsChanged(draft.servings > 1 ? draft.servings - 1 : 1),
                  ),
                  Text("${draft.servings}", style: TypeTokens.heading),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline, color: ColorTokens.accentWarm),
                    onPressed: () => onServingsChanged(draft.servings + 1),
                  ),
                ],
              )
            ],
          ),
          const SizedBox(height: 16),
          
          // Forgiveness / Sensitivity
          const Text("How forgiving is this?", style: TypeTokens.label),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              _buildChoiceChip("Very forgiving", draft.sensitivity),
              _buildChoiceChip("Medium", draft.sensitivity),
              _buildChoiceChip("Timing matters", draft.sensitivity),
            ],
          ),
          
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 16),

          // Notes
          const Text("Notes & Watch-outs", style: TypeTokens.label),
          const SizedBox(height: 8),
          TextField(
            controller: TextEditingController(text: draft.notes)..selection = TextSelection.fromPosition(TextPosition(offset: draft.notes.length)),
            decoration: const InputDecoration(
              hintText: "e.g., Opens don't vary, but pan size does.",
              border: OutlineInputBorder(),
              isDense: true,
            ),
            maxLines: 3,
            style: TypeTokens.body,
            onChanged: onNotesChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildChoiceChip(String label, String selected) {
    final isSelected = label == selected;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (val) {
        if (val) onSensitivityChanged(label);
      },
      backgroundColor: ColorTokens.surfaceSecondary,
      selectedColor: ColorTokens.accentWarm.withOpacity(0.3),
      // checkColor removed for compatibility
      labelStyle: TextStyle(
        color: isSelected ? ColorTokens.inkPrimary : ColorTokens.inkSecondary,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }
}
