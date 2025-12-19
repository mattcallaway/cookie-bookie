import 'package:flutter/material.dart';
import 'package:cookie_bookie/theme/color_tokens.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';
import 'package:cookie_bookie/features/recipes/models/recipe_draft.dart';
import 'package:cookie_bookie/features/recipes/constants/cooking_constants.dart';
import 'package:cookie_bookie/shared/widgets/primary_button.dart';
import 'package:cookie_bookie/features/recipes/widgets/pickers/reference_picker_sheet.dart';

class HeatPickerSheet extends StatefulWidget {
  final HeatData? initialData;
  final List<IngredientDraft> ingredients;
  final List<StepDraft> steps;
  final int stepIndex;
  final Function(HeatData) onSave;

  const HeatPickerSheet({
    super.key, 
    this.initialData, 
    required this.ingredients,
    required this.steps,
    required this.stepIndex,
    required this.onSave
  });

  @override
  State<HeatPickerSheet> createState() => _HeatPickerSheetState();
}

class _HeatPickerSheetState extends State<HeatPickerSheet> {
  late HeatData _currentData;
  late FixedExtentScrollController _tempController;
  
  // Roller Range: 250 - 500 in steps of 5
  // Index 0 = 250. 
  // Formula: Temp = 250 + (index * 5)
  // Index = (Temp - 250) / 5
  
  @override
  void initState() {
    super.initState();
    _currentData = widget.initialData?.copy() ?? HeatData(temperature: 350, category: 'Dry');
    
    // Clamp temp for roller
    double temp = _currentData.temperature;
    if (temp < 250) temp = 250;
    if (temp > 500) temp = 500;
    
    int initialIndex = ((temp - 250) / 5).round();
    _tempController = FixedExtentScrollController(initialItem: initialIndex);
  }
  
  @override
  void dispose() {
    _tempController.dispose();
    super.dispose();
  }

  void _onTempChanged(int index) {
    setState(() {
      _currentData.temperature = 250.0 + (index * 5);
    });
  }

  void _showReferencePicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ReferencePickerSheet(
        ingredients: widget.ingredients,
        steps: widget.steps,
        currentStepIndex: widget.stepIndex,
        initialIngredients: _currentData.appliesToIngredients,
        initialOutputs: _currentData.appliesToOutputs,
        initialCustom: _currentData.appliesToCustom,
        onSave: (ings, outs, custom) {
          setState(() {
            _currentData.appliesToIngredients = ings;
            _currentData.appliesToOutputs = outs;
            _currentData.appliesToCustom = custom;
          });
          Navigator.pop(context);
        },
      ),
    );
  }
  
  String _getAppliesToSummary() {
    final count = _currentData.appliesToIngredients.length + _currentData.appliesToOutputs.length + _currentData.appliesToCustom.length;
    if (count == 0) return "Nothing specific";
    return "$count items";
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 600, // Fixed height for ease
      decoration: const BoxDecoration(
        color: ColorTokens.surfacePrimary,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40, height: 4,
              decoration: BoxDecoration(color: ColorTokens.surfaceSecondary, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12),
            child: Column(
               crossAxisAlignment: CrossAxisAlignment.stretch,
               children: [
                 Text("Applies to", style: TypeTokens.label.copyWith(color: ColorTokens.inkMuted)),
                 const SizedBox(height: 8),
                 Wrap(
                   spacing: 8,
                   runSpacing: 8,
                   crossAxisAlignment: WrapCrossAlignment.center,
                   children: [
                      // Ingredients
                      ..._currentData.appliesToIngredients.map((id) {
                         final ing = widget.ingredients.firstWhere((i) => i.id == id, orElse: () => IngredientDraft(text: '?'));
                         return Chip(
                           label: Text(ing.text),
                           backgroundColor: ColorTokens.surfaceSecondary,
                           onDeleted: () => setState(() => _currentData.appliesToIngredients.remove(id)),
                         );
                      }),
                      // Outputs
                      ..._currentData.appliesToOutputs.map((out) {
                         return Chip(
                           label: Text(out.output),
                           backgroundColor: ColorTokens.surfaceSecondary,
                           onDeleted: () => setState(() => _currentData.appliesToOutputs.remove(out)),
                         );
                      }),
                      // Custom
                      ..._currentData.appliesToCustom.map((txt) {
                         return Chip(
                           label: Text(txt),
                           backgroundColor: ColorTokens.surfaceSecondary,
                           onDeleted: () => setState(() => _currentData.appliesToCustom.remove(txt)),
                         );
                      }),
                      // Add Button
                      ActionChip(
                        avatar: const Icon(Icons.add, size: 16, color: ColorTokens.brandPrimary),
                        label: const Text("Add items"),
                        backgroundColor: Colors.transparent,
                        side: const BorderSide(color: ColorTokens.strokeLight),
                        onPressed: _showReferencePicker,
                      )
                   ],
                 ),
                 const SizedBox(height: 16),
                 const Divider(height: 1),
               ],
            ),
          ),
          
          // Segments
          Container(
             margin: const EdgeInsets.symmetric(horizontal: 16),
             padding: const EdgeInsets.all(4),
             decoration: BoxDecoration(
               color: ColorTokens.surfaceSecondary,
               borderRadius: BorderRadius.circular(12),
             ),
             child: Row(
               children: [
                 _buildSegment("Dry Heat", "Dry"),
                 _buildSegment("Wet Heat", "Wet"),
               ],
             ),
          ),
          
          const SizedBox(height: 16),
          
          // Content
          Expanded(
            child: Row(
              children: [
                // Methods List
                Expanded(
                  flex: 3,
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: _currentData.category == 'Dry' 
                      ? CookingConstants.dryHeatMethods.map(_buildMethodChip).toList()
                      : CookingConstants.wetHeatMethods.map(_buildMethodChip).toList(),
                  ),
                ),
                
                // Vertical Divider
                Container(width: 1, color: ColorTokens.surfaceSecondary, margin: const EdgeInsets.symmetric(vertical: 24)),
                
                // Temp Roller OR Intensity Chips
                Expanded(
                  flex: 2,
                  child: _currentData.category == 'Dry' 
                  ? Column(
                    children: [
                       Padding(
                        padding: const EdgeInsets.only(top: 16, bottom: 8),
                        child: Text("Temp (°F)", style: TypeTokens.label),
                      ),
                      Expanded(
                        child: ListWheelScrollView.useDelegate(
                          controller: _tempController,
                          itemExtent: 40,
                          physics: const FixedExtentScrollPhysics(),
                          onSelectedItemChanged: _onTempChanged,
                          childDelegate: ListWheelChildBuilderDelegate(
                            builder: (context, index) {
                              final temp = 250 + (index * 5);
                              final isSelected = temp == _currentData.temperature;
                              return Center(
                                child: Text(
                                  "$temp°",
                                  style: isSelected 
                                    ? const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: ColorTokens.inkPrimary)
                                    : const TextStyle(fontSize: 18, color: ColorTokens.inkMuted),
                                ),
                              );
                            },
                            childCount: ((500 - 250) / 5).round() + 1,
                          ),
                        ),
                      ),
                    ],
                  )
                  : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                       Text("Intensity", style: TypeTokens.label.copyWith(color: ColorTokens.inkMuted)),
                       const SizedBox(height: 16),
                       _buildIntensityChip("Low"),
                       _buildIntensityChip("Medium"),
                       _buildIntensityChip("High"),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: PrimaryButton(
              label: "Save Heat  •  ${_currentData.summary}",
              onPressed: () => widget.onSave(_currentData),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
  
  Widget _buildIntensityChip(String level) {
    final isSelected = _currentData.intensity == level;
    return GestureDetector(
      onTap: () => setState(() => _currentData.intensity = level),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? ColorTokens.brandPrimary : ColorTokens.surfaceElevated,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: isSelected ? Colors.transparent : ColorTokens.surfaceSecondary),
        ),
        child: Text(level, style: isSelected ? const TextStyle(color: Colors.white, fontWeight: FontWeight.bold) : TypeTokens.body),
      ),
    );
  }

  Widget _buildSegment(String label, String value) {
     final isSelected = _currentData.category == value;
     return Expanded(
       child: GestureDetector(
         onTap: () => setState(() {
           _currentData.category = value;
           _currentData.method = null; // Reset method on swap
           
           if (value == 'Wet') {
              _currentData.intensity ??= 'Medium';
           }
         }),
         child: Container(
           padding: const EdgeInsets.symmetric(vertical: 8),
           alignment: Alignment.center,
           decoration: BoxDecoration(
             color: isSelected ? ColorTokens.surfacePrimary : Colors.transparent,
             borderRadius: BorderRadius.circular(8),
             boxShadow: isSelected ? [const BoxShadow(color: Colors.black12, blurRadius: 4)] : null,
           ),
           child: Text(label, style: isSelected ? TypeTokens.label : TypeTokens.body.copyWith(color: ColorTokens.inkSecondary)),
         ),
       ),
     );
  }
  
  Widget _buildMethodChip(String method) {
    final isSelected = _currentData.method == method;
    return GestureDetector(
      onTap: () => setState(() => _currentData.method = method),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? ColorTokens.brandPrimary : ColorTokens.surfaceElevated,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: isSelected ? Colors.transparent : ColorTokens.surfaceSecondary),
        ),
        child: Text(method, style: isSelected ? const TextStyle(color: Colors.white) : TypeTokens.body),
      ),
    );
  }
}
