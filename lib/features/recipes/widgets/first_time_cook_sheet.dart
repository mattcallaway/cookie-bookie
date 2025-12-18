import 'package:flutter/material.dart';
import 'package:cookie_bookie/theme/color_tokens.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';
import 'package:cookie_bookie/shared/copy_primitives.dart';
import 'package:cookie_bookie/shared/widgets/primary_button.dart';

class FirstTimeCookSheet extends StatelessWidget {
  final VoidCallback onAddOvenTemp;
  final VoidCallback onAddTimeHint;
  final VoidCallback onAddWatchOut;

  const FirstTimeCookSheet({
    super.key,
    required this.onAddOvenTemp,
    required this.onAddTimeHint,
    required this.onAddWatchOut,
  });

  @override
  Widget build(BuildContext context) {
     return Container(
       padding: const EdgeInsets.all(24),
       decoration: const BoxDecoration(
         color: ColorTokens.surfacePrimary,
         borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
       ),
       child: Column(
         mainAxisSize: MainAxisSize.min,
         crossAxisAlignment: CrossAxisAlignment.start,
         children: [
           const Text("Make it easier for a first-timer?", style: TypeTokens.heading),
           const SizedBox(height: 8),
           const Text(
             "A few small hints can save the day.",
             style: TypeTokens.body,
           ),
           const SizedBox(height: 24),
           
           _buildAction(
             icon: Icons.thermostat,
             label: "Add Oven Temperature",
             onTap: () {
               onAddOvenTemp();
               Navigator.pop(context);
             },
           ),
           _buildAction(
             icon: Icons.timer_outlined,
             label: "Add Timing or \"Doneness\" Hint",
             onTap: () {
               onAddTimeHint();
               Navigator.pop(context);
             },
           ),
           _buildAction(
             icon: Icons.lightbulb_outline,
             label: "Add a \"Watch Out\" Note",
             onTap: () {
               onAddWatchOut();
               Navigator.pop(context);
             },
           ),
           
           const SizedBox(height: 16),
           Center(
             child: TextButton(
               onPressed: () => Navigator.pop(context),
               child: const Text("Looks good as is", style: TextStyle(color: ColorTokens.inkMuted)),
             ),
           )
         ],
       ),
     );
  }

  Widget _buildAction({required IconData icon, required String label, required VoidCallback onTap}) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: ColorTokens.surfaceSecondary, borderRadius: BorderRadius.circular(8)),
        child: Icon(icon, color: ColorTokens.accentWarm, size: 20),
      ),
      title: Text(label, style: TypeTokens.body),
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
    );
  }
}
