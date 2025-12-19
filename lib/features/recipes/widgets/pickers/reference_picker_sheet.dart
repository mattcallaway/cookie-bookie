import 'package:flutter/material.dart';
import 'package:cookie_bookie/theme/color_tokens.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';
import 'package:cookie_bookie/features/recipes/models/recipe_draft.dart';

class ReferencePickerSheet extends StatefulWidget {
  final List<IngredientDraft> ingredients;
  final List<StepDraft> steps;
  final int currentStepIndex; // To filter outputs from ONLY prior steps
  
  // Initial Selections
  final List<String> initialIngredients;
  final List<StepOutputRef> initialOutputs;
  final List<String> initialCustom;
  
  final Function(
    List<String> ingredients, 
    List<StepOutputRef> outputs, 
    List<String> custom
  ) onSave;

  const ReferencePickerSheet({
    super.key,
    required this.ingredients,
    required this.steps,
    required this.currentStepIndex,
    required this.initialIngredients,
    required this.initialOutputs,
    required this.initialCustom,
    required this.onSave,
  });

  @override
  State<ReferencePickerSheet> createState() => _ReferencePickerSheetState();
}

class _ReferencePickerSheetState extends State<ReferencePickerSheet> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  // Selection State
  late Set<String> _selectedIngs;
  late List<StepOutputRef> _selectedOutputs; // List to allow same output used multiple times? Actually Set is better but Ref object equality might be tricky. Using List with dedupe logic if needed.
  late List<String> _selectedCustom;
  
  final _customController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedIngs = Set.from(widget.initialIngredients);
    _selectedOutputs = widget.initialOutputs.map((e) => StepOutputRef(e.stepId, e.output)).toList();
    _selectedCustom = List.from(widget.initialCustom);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: const BoxDecoration(
        color: ColorTokens.surfacePrimary,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 40, height: 4,
              decoration: BoxDecoration(color: ColorTokens.strokeLight, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8.0),
            child: Row(
               mainAxisAlignment: MainAxisAlignment.spaceBetween,
               children: [
                 Text("Select Items", style: TypeTokens.heading.copyWith(fontSize: 18)),
                 TextButton(
                   onPressed: () => widget.onSave(
                      _selectedIngs.toList(),
                      _selectedOutputs,
                      _selectedCustom,
                   ), 
                   child: const Text("Done", style: TextStyle(fontWeight: FontWeight.bold))
                 ),
               ],
            ),
          ),
          
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                // Custom Entry
                _buildCustomEntry(),
                const SizedBox(height: 16),
                
                // Ingredients Section
                if (widget.ingredients.isNotEmpty) ...[
                   _buildSectionHeader("Ingredients"),
                   ..._buildIngredientItems(),
                   const SizedBox(height: 16),
                ],
                
                // Outputs Section
                _buildSectionHeader("Outputs from previous steps"),
                ..._buildOutputItems(),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(title, style: TypeTokens.label.copyWith(color: ColorTokens.inkMuted)),
    );
  }
  
  Widget _buildCustomEntry() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _customController,
                decoration: const InputDecoration(
                  hintText: "Add custom item...",
                  isDense: true,
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
                onSubmitted: (val) => _addCustom(),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              icon: const Icon(Icons.add),
              onPressed: _addCustom,
              style: IconButton.styleFrom(backgroundColor: ColorTokens.surfaceSecondary, foregroundColor: ColorTokens.inkPrimary),
            )
          ],
        ),
        if (_selectedCustom.isNotEmpty) 
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _selectedCustom.map((item) => InputChip(
                label: Text(item),
                onDeleted: () => setState(() => _selectedCustom.remove(item)),
                backgroundColor: ColorTokens.surfaceSecondary,
              )).toList(),
            ),
          )
      ],
    );
  }

  List<Widget> _buildIngredientItems() {
    return widget.ingredients.where((i) => i.text.isNotEmpty).map((ing) {
       final isSelected = _selectedIngs.contains(ing.id);
       return CheckboxListTile(
         value: isSelected,
         title: Text(ing.text, style: TypeTokens.body),
         contentPadding: EdgeInsets.zero,
         dense: true,
         activeColor: ColorTokens.brandPrimary,
         onChanged: (val) {
           setState(() {
             if (val == true) {
               _selectedIngs.add(ing.id);
             } else {
               _selectedIngs.remove(ing.id);
             }
           });
         },
       );
    }).toList();
  }
  
  List<Widget> _buildOutputItems() {
    // Gather outputs
    final availableOutputs = <_OutputOption>[];
    for (int i = 0; i < widget.currentStepIndex; i++) {
       if (i >= widget.steps.length) break;
       final step = widget.steps[i];
       for (final out in step.outputs) {
         availableOutputs.add(_OutputOption(
           stepId: step.id,
           stepIndex: i + 1,
           outputLabel: out,
         ));
       }
    }
    
    if (availableOutputs.isEmpty) {
      return [const Text("No outputs available from previous steps.", style: TextStyle(color: ColorTokens.inkMuted, fontStyle: FontStyle.italic))];
    }

    return availableOutputs.map((opt) {
       final isSelected = _selectedOutputs.any((s) => s.stepId == opt.stepId && s.output == opt.outputLabel);
       return CheckboxListTile(
         value: isSelected,
         title: Text(opt.outputLabel, style: TypeTokens.body),
         subtitle: Text("Step ${opt.stepIndex}", style: TypeTokens.helper),
         contentPadding: EdgeInsets.zero,
         dense: true,
         activeColor: ColorTokens.brandPrimary,
         onChanged: (val) {
           setState(() {
             if (val == true) {
               _selectedOutputs.add(StepOutputRef(opt.stepId, opt.outputLabel));
             } else {
               _selectedOutputs.removeWhere((s) => s.stepId == opt.stepId && s.output == opt.outputLabel);
             }
           });
         },
       );
    }).toList();
  }
  
  void _addCustom() {
    final txt = _customController.text.trim();
    if (txt.isNotEmpty && !_selectedCustom.contains(txt)) {
      setState(() {
        _selectedCustom.add(txt);
        _customController.clear();
      });
    }
  }
}

class _OutputOption {
  final String stepId;
  final int stepIndex;
  final String outputLabel;
  _OutputOption({required this.stepId, required this.stepIndex, required this.outputLabel});
}
