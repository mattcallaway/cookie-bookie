import 'package:flutter/material.dart';
import 'package:cookie_bookie/theme/color_tokens.dart';

class StepHelperTray extends StatelessWidget {
  final Function(String type) onAddHelper;

  const StepHelperTray({super.key, required this.onAddHelper});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: ColorTokens.surfaceSecondary,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildBtn(Icons.local_fire_department, "Heat", () => onAddHelper('heat')),
          _buildBtn(Icons.kitchen, "Prep", () => onAddHelper('prep')),
          _buildBtn(Icons.timer, "Time", () => onAddHelper('time')),
          _buildBtn(Icons.soup_kitchen, "Combine", () => onAddHelper('combine')), // Bowl icon
          _buildBtn(Icons.output, "Output", () => onAddHelper('output')),
          // _buildBtn(Icons.link, "Link", () => onAddHelper('link')), // Hidden for now per design
        ],
      ),
    );
  }

  Widget _buildBtn(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: ColorTokens.inkSecondary),
            Text(label, style: const TextStyle(fontSize: 10, color: ColorTokens.inkSecondary)),
          ],
        ),
      ),
    );
  }
}
