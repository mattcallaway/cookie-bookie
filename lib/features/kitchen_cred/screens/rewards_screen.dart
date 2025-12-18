import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cookie_bookie/theme/color_tokens.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';
import 'package:cookie_bookie/features/kitchen_cred/repositories/kitchen_cred_repository.dart';
import 'package:cookie_bookie/shared/state/user_state.dart';
import 'package:cookie_bookie/shared/widgets/primary_button.dart';

class RewardsScreen extends StatelessWidget {
  const RewardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final credRepo = context.watch<KitchenCredRepository>();
    final allRewards = credRepo.allRewards;
    final score = credRepo.totalScore;

    return Scaffold(
      backgroundColor: ColorTokens.surfacePrimary,
      appBar: AppBar(title: const Text("Rewards"), elevation: 0),
      body: ListView.separated(
        padding: const EdgeInsets.all(24),
        itemCount: allRewards.length,
        separatorBuilder: (_, __) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          final reward = allRewards[index];
          final isUnlocked = credRepo.isRewardUnlocked(reward.id);
          final isEquipped = credRepo.equippedApronId == reward.id;

          return Card(
             color: isEquipped ? ColorTokens.surfaceSecondary : ColorTokens.surfaceElevated,
             elevation: 0,
             shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: isEquipped 
                    ? const BorderSide(color: ColorTokens.accentWarm, width: 2) 
                    : BorderSide.none
             ),
             child: Padding(
               padding: const EdgeInsets.all(16),
               child: Row(
                 children: [
                   Container(
                     width: 56,
                     height: 56,
                     decoration: BoxDecoration(
                       color: ColorTokens.surfacePrimary,
                       borderRadius: BorderRadius.circular(12),
                     ),
                     child: Icon(
                       reward.type.index == 0 ? Icons.checkroom : Icons.military_tech,
                       color: isUnlocked ? ColorTokens.inkPrimary : ColorTokens.inkMuted,
                     ),
                   ),
                   const SizedBox(width: 16),
                   Expanded(
                     child: Column(
                       crossAxisAlignment: CrossAxisAlignment.start,
                       children: [
                         Text(reward.name, style: TypeTokens.body.copyWith(
                           fontWeight: isEquipped ? FontWeight.bold : FontWeight.normal
                         )),
                         const SizedBox(height: 4),
                         if (isUnlocked)
                           Text(isEquipped ? "Equipped" : "Unlocked", style: TypeTokens.helper.copyWith(color: ColorTokens.accentWarm))
                         else if (reward.unlockCost > 0)
                           Text("Needs ${reward.unlockCost} Cred", style: TypeTokens.helper)
                         else
                           Text("Complete milestone: ${reward.unlockedByMilestoneCode}", style: TypeTokens.helper)
                       ],
                     ),
                   ),
                     if (isUnlocked)
                       if (!isEquipped && reward.type.index == 0) // Only equip aprons
                         TextButton(
                           onPressed: () {
                             final userId = context.read<UserState>().currentUser?.uid;
                             if (userId != null) credRepo.equipApron(userId, reward.id);
                           },
                           child: const Text("Equip")
                         )
                     else if (isEquipped)
                       const Icon(Icons.check, color: ColorTokens.accentWarm)
                     else
                       const SizedBox.shrink()
                   else
                     TextButton(
                       onPressed: (reward.unlockCost > 0 && score >= reward.unlockCost) 
                         ? () => credRepo.unlockReward(reward.id)
                         : null, 
                       child: const Text("Unlock")
                     )
                 ],
               ),
             ),
          );
        },
      ),
    );
  }
}
