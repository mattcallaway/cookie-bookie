import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cookie_bookie/theme/color_tokens.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';
import 'package:cookie_bookie/features/kitchen_cred/repositories/kitchen_cred_repository.dart';
import 'package:cookie_bookie/features/kitchen_cred/screens/rewards_screen.dart';

class KitchenCornerWidget extends StatelessWidget {
  const KitchenCornerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final credRepo = context.watch<KitchenCredRepository>();
    final score = credRepo.totalScore;
    final milestones = credRepo.myMilestones;

    return Card(
      color: ColorTokens.surfaceElevated,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: ColorTokens.surfaceSecondary)
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Kitchen Corner", style: TypeTokens.heading),
                // Stub: Score visibility toggle could be here
                Container(
                   padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                   decoration: BoxDecoration(color: ColorTokens.surfaceSecondary, borderRadius: BorderRadius.circular(12)),
                   child: Text("$score Cred", style: TypeTokens.label)
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text("Milestones", style: TypeTokens.label),
            const SizedBox(height: 8),
            if (milestones.isEmpty)
              const Text("Cook and share to find little moments.", style: TypeTokens.helper)
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: milestones.map((m) => Tooltip(
                  message: m.description,
                  child: Chip(
                    label: Text(m.title),
                    backgroundColor: ColorTokens.surfaceSecondary,
                  ),
                )).toList(),
              ),
              
            const SizedBox(height: 24),
            Row(
              children: [
                 const Expanded(
                   child: Column(
                     crossAxisAlignment: CrossAxisAlignment.start,
                     children: [
                       Text("Rewards", style: TypeTokens.label),
                       SizedBox(height: 4),
                       Text("Aprons & Badges", style: TypeTokens.helper),
                     ],
                   )
                 ),
                 TextButton(
                   onPressed: () {
                     Navigator.push(
                       context,
                       MaterialPageRoute(builder: (_) => const RewardsScreen()),
                     );
                   }, 
                   child: const Text("Open Inventory")
                 )
              ],
            )
          ],
        ),
      ),
    );
  }
}
