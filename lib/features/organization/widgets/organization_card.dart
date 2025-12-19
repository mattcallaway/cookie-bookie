import 'package:flutter/material.dart';
import 'package:cookie_bookie/theme/color_tokens.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';
import 'package:cookie_bookie/features/organization/models/vocab_models.dart';

class OrganizationCard extends StatelessWidget {
  final List<CategoryRef> categories;
  final List<TagRef> tags;
  final VoidCallback onEditCategories;
  final VoidCallback onEditTags;

  const OrganizationCard({
    super.key,
    required this.categories,
    required this.tags,
    required this.onEditCategories,
    required this.onEditTags,
  });

  @override
  Widget build(BuildContext context) {
    final catCount = categories.length;
    final tagCount = tags.length;
    final summary = _getSummary(catCount, tagCount);

    return Card(
      elevation: 0,
      color: ColorTokens.surfaceElevated,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: ColorTokens.strokeLight),
      ),
      child: ExpansionTile(
        shape: const Border(), // Remove internal borders
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        title: Text("Organization", style: TypeTokens.label),
        subtitle: Text(summary, style: TypeTokens.helper.copyWith(color: ColorTokens.inkMuted)),
        childrenPadding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
        children: [
          _buildSection(
            title: "Categories",
            items: categories.map((c) => c.name).toList().cast<String>(),
            emptyLabel: "Add categories...",
            onTap: onEditCategories,
          ),
          const SizedBox(height: 16),
          _buildSection(
            title: "Tags",
            items: tags.map((t) => t.name).toList().cast<String>(),
            emptyLabel: "Add tags...",
            onTap: onEditTags,
          ),
        ],
      ),
    );
  }

  String _getSummary(int cats, int tags) {
    if (cats == 0 && tags == 0) return "Uncategorized";
    final List<String> parts = [];
    if (cats > 0) parts.add("$cats Category${cats > 1 ? 's' : ''}");
    if (tags > 0) parts.add("$tags Tag${tags > 1 ? 's' : ''}");
    return parts.join(" • ");
  }

  Widget _buildSection({
    required String title,
    required List<String> items,
    required String emptyLabel,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        color: Colors.transparent, // Hit test
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: TypeTokens.helper.copyWith(fontWeight: FontWeight.bold)),
                Icon(Icons.edit, size: 14, color: ColorTokens.inkMuted),
              ],
            ),
            const SizedBox(height: 8),
            if (items.isEmpty)
              Text(emptyLabel, style: const TextStyle(color: ColorTokens.inkMuted, fontStyle: FontStyle.italic))
            else
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: items.map((item) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: ColorTokens.surfaceSecondary,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(item, style: TypeTokens.helper),
                )).toList(),
              ),
          ],
        ),
      ),
    );
  }
}
