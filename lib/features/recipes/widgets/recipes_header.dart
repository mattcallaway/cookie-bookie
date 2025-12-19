import 'package:flutter/material.dart';
import 'package:cookie_bookie/theme/color_tokens.dart';
import 'package:cookie_bookie/features/groups/models/group_models.dart';

class RecipesHeader extends StatelessWidget {
  final bool isGroupMode;
  final ValueChanged<bool> onModeChanged;
  final Group? selectedGroup;
  final VoidCallback onGroupTap;
  final VoidCallback onSearchTap;
  final VoidCallback onFilterTap;

  const RecipesHeader({
    super.key,
    required this.isGroupMode,
    required this.onModeChanged,
    this.selectedGroup,
    required this.onGroupTap,
    required this.onSearchTap,
    required this.onFilterTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 1. Toggle
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: ColorTokens.surfaceSecondary,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: ColorTokens.strokeLight),
            ),
            padding: const EdgeInsets.all(4),
            child: Row(
              children: [
                _buildToggleItem(
                  context: context,
                  label: "My Recipes",
                  isSelected: !isGroupMode,
                  onTap: () => onModeChanged(false),
                ),
                _buildToggleItem(
                  context: context,
                  label: "Group Recipes",
                  isSelected: isGroupMode,
                  onTap: () => onModeChanged(true),
                )
              ],
            ),
          ),
        ),
        
        // 2. Group Scope Picker (Conditional)
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: isGroupMode ? 48 : 0,
          child: isGroupMode 
            ? ListView(
               scrollDirection: Axis.horizontal,
               padding: const EdgeInsets.symmetric(horizontal: 16),
               children: [
                 GestureDetector(
                   onTap: onGroupTap,
                   child: Container(
                     padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                     decoration: BoxDecoration(
                       color: ColorTokens.brandPrimary.withOpacity(0.1),
                       borderRadius: BorderRadius.circular(20),
                       border: Border.all(color: ColorTokens.brandPrimary.withOpacity(0.3)),
                     ),
                     child: Row(
                       mainAxisSize: MainAxisSize.min,
                       children: [
                         const Icon(Icons.group, size: 16, color: ColorTokens.brandPrimary),
                         const SizedBox(width: 8),
                         Text(
                           selectedGroup?.name ?? "All Groups",
                           style: const TextStyle(
                             color: ColorTokens.brandPrimary,
                             fontWeight: FontWeight.bold,
                           ),
                         ),
                         const SizedBox(width: 4),
                         const Icon(Icons.arrow_drop_down, color: ColorTokens.brandPrimary),
                       ],
                     ),
                   ),
                 )
               ],
            )
            : const SizedBox.shrink(),
        ),

        // 3. Search Bar
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: GestureDetector(
            onTap: onSearchTap, // Open Search/Filter
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: ColorTokens.strokeLight),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  )
                ]
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, color: ColorTokens.inkMuted),
                  const SizedBox(width: 12),
                  Text("Search recipes...", style: TextStyle(color: ColorTokens.inkMuted.withOpacity(0.7))),
                  const Spacer(),
                  GestureDetector(
                    onTap: onFilterTap,
                     child: const Icon(Icons.tune, color: ColorTokens.inkSecondary),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildToggleItem({
    required BuildContext context,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            boxShadow: isSelected 
              ? [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 2, offset: const Offset(0, 1))]
              : [],
          ),
          child: Text(
            label,
            style: TextStyle(
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected ? ColorTokens.inkPrimary : ColorTokens.inkMuted,
            ),
          ),
        ),
      ),
    );
  }
}
