import 'package:flutter/material.dart';
import 'package:cookie_bookie/theme/color_tokens.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';

class IngredientCard extends StatelessWidget {
  final String text;
  final ValueChanged<String> onChanged;
  final VoidCallback onDelete;
  final bool isHeader;

  const IngredientCard({
    super.key,
    required this.text,
    required this.onChanged,
    required this.onDelete,
    this.isHeader = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 0,
       shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: ColorTokens.surfaceSecondary),
      ),
      color: ColorTokens.surfaceElevated,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            const Icon(Icons.drag_indicator, color: ColorTokens.inkMuted, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: TextEditingController(text: text)..selection = TextSelection.fromPosition(TextPosition(offset: text.length)),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText: "e.g., 2 cups flour",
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
              tooltip: "Remove",
            )
          ],
        ),
      ),
    );
  }
}
