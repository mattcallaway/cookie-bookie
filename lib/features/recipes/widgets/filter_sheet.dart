import 'package:flutter/material.dart';
import 'package:cookie_bookie/theme/color_tokens.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';

class FilterSheet extends StatefulWidget {
  final List<String> availableCategories;
  final List<String> availableTags;
  final List<String> selectedCategories;
  final List<String> selectedTags;
  final ValueChanged<FilterResult> onApply;

  const FilterSheet({
    super.key,
    required this.availableCategories,
    required this.availableTags,
    required this.selectedCategories,
    required this.selectedTags,
    required this.onApply,
  });

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class FilterResult {
  final List<String> categories;
  final List<String> tags;
  // Sorting could go here too
  
  FilterResult({required this.categories, required this.tags});
}

class _FilterSheetState extends State<FilterSheet> {
  late List<String> _cats;
  late List<String> _tags;

  @override
  void initState() {
    super.initState();
    _cats = List.from(widget.selectedCategories);
    _tags = List.from(widget.selectedTags);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: ColorTokens.surfacePrimary,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Filter Recipes", style: TypeTokens.heading),
              TextButton(
                onPressed: () {
                   setState(() {
                     _cats.clear();
                     _tags.clear();
                   });
                },
                child: const Text("Clear all"),
              )
            ],
          ),
          const SizedBox(height: 16),
          
          if (widget.availableCategories.isNotEmpty) ...[
            Text("Categories", style: TypeTokens.label),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: widget.availableCategories.map((c) => FilterChip(
                label: Text(c),
                selected: _cats.contains(c),
                onSelected: (val) {
                  setState(() => val ? _cats.add(c) : _cats.remove(c));
                },
                backgroundColor: ColorTokens.surfaceSecondary,
                selectedColor: ColorTokens.brandPrimary.withOpacity(0.2),
                labelStyle: TextStyle(
                  color: _cats.contains(c) ? ColorTokens.brandPrimary : ColorTokens.inkPrimary,
                ),
                side: BorderSide.none,
              )).toList(),
            ),
            const SizedBox(height: 24),
          ],
          
          if (widget.availableTags.isNotEmpty) ...[
            Text("Tags", style: TypeTokens.label),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: widget.availableTags.map((t) => FilterChip(
                label: Text(t),
                selected: _tags.contains(t),
                onSelected: (val) {
                  setState(() => val ? _tags.add(t) : _tags.remove(t));
                },
                 backgroundColor: ColorTokens.surfaceSecondary,
                selectedColor: ColorTokens.brandPrimary.withOpacity(0.2),
                labelStyle: TextStyle(
                  color: _tags.contains(t) ? ColorTokens.brandPrimary : ColorTokens.inkPrimary,
                ),
                side: BorderSide.none,
              )).toList(),
            ),
             const SizedBox(height: 24),
          ],
          
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel"),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: FilledButton(
                  onPressed: () {
                     widget.onApply(FilterResult(categories: _cats, tags: _tags));
                     Navigator.pop(context);
                  },
                  child: const Text("Apply Filters"),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
