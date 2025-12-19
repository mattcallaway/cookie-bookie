import 'package:flutter/material.dart';
import 'package:cookie_bookie/theme/color_tokens.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';
import 'package:cookie_bookie/features/recipes/models/recipe_draft.dart';
import 'package:cookie_bookie/features/recipes/constants/cooking_constants.dart';
import 'package:cookie_bookie/shared/widgets/primary_button.dart';

class TimePickerSheet extends StatefulWidget {
  final TimeData? initialData;
  final Function(TimeData) onSave;

  const TimePickerSheet({super.key, this.initialData, required this.onSave});

  @override
  State<TimePickerSheet> createState() => _TimePickerSheetState();
}

class _TimePickerSheetState extends State<TimePickerSheet> {
  late TimeData _currentData;
  late FixedExtentScrollController _durationController;
  
  // Duration Roller: 1 min to 120 min
  
  @override
  void initState() {
    super.initState();
    _currentData = widget.initialData?.copy() ?? TimeData(durationSeconds: 300, isCondition: false);
    
    int minutes = (_currentData.durationSeconds ?? 300) ~/ 60;
    if (minutes < 1) minutes = 1;
    if (minutes > 120) minutes = 120;
    
    _durationController = FixedExtentScrollController(initialItem: minutes - 1);
  }
  
  @override
  void dispose() {
    _durationController.dispose();
    super.dispose();
  }

  void _onDurationChanged(int index) {
    setState(() {
      _currentData.durationSeconds = (index + 1) * 60;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 600,
      decoration: const BoxDecoration(
        color: ColorTokens.surfacePrimary,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40, height: 4,
              decoration: BoxDecoration(color: ColorTokens.surfaceSecondary, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text("Set Time", style: TypeTokens.heading.copyWith(fontSize: 20)),
          ),
          
          // Toggle
           Container(
             margin: const EdgeInsets.symmetric(horizontal: 16),
             padding: const EdgeInsets.all(4),
             decoration: BoxDecoration(
               color: ColorTokens.surfaceSecondary,
               borderRadius: BorderRadius.circular(12),
             ),
             child: Row(
               children: [
                 _buildSegment("Duration", false),
                 _buildSegment("Until...", true),
               ],
             ),
          ),
          
          const SizedBox(height: 16),
          
          Expanded(
            child: _currentData.isCondition 
               ? ListView(
                   padding: const EdgeInsets.symmetric(horizontal: 16),
                   children: CookingConstants.timeConditions.map(_buildConditionChip).toList(),
                 )
               : Row(
                   mainAxisAlignment: MainAxisAlignment.center,
                   children: [
                     SizedBox(
                       width: 100,
                       child: ListWheelScrollView.useDelegate(
                          controller: _durationController,
                          itemExtent: 50,
                          physics: const FixedExtentScrollPhysics(),
                          onSelectedItemChanged: _onDurationChanged,
                          childDelegate: ListWheelChildBuilderDelegate(
                            builder: (context, index) {
                              final min = index + 1;
                              final isSelected = min == ((_currentData.durationSeconds ?? 0) / 60).round();
                              return Center(
                                child: Text(
                                  "$min min",
                                  style: isSelected 
                                    ? const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: ColorTokens.brandPrimary)
                                    : const TextStyle(fontSize: 20, color: ColorTokens.inkMuted),
                                ),
                              );
                            },
                            childCount: 120,
                          ),
                       ),
                     ),
                   ],
                 ),
          ),
          
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: PrimaryButton(
              label: "Save Time  •  ${_currentData.summary}",
              onPressed: () => widget.onSave(_currentData),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
  
  Widget _buildSegment(String label, bool isCondition) {
     final isSelected = _currentData.isCondition == isCondition;
     return Expanded(
       child: GestureDetector(
         onTap: () => setState(() => _currentData.isCondition = isCondition),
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
  
  Widget _buildConditionChip(String condition) {
    final isSelected = _currentData.condition == condition;
    return GestureDetector(
      onTap: () => setState(() => _currentData.condition = condition),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? ColorTokens.brandPrimary : ColorTokens.surfaceElevated,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: isSelected ? Colors.transparent : ColorTokens.surfaceSecondary),
        ),
        child: Text(condition, style: isSelected ? const TextStyle(color: Colors.white) : TypeTokens.body),
      ),
    );
  }
}
