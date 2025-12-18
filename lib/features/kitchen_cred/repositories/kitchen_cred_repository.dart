import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'package:cookie_bookie/features/kitchen_cred/models/cred_models.dart';

class KitchenCredRepository extends ChangeNotifier {
  final List<KitchenCredLedgerEntry> _ledger = [];
  final List<Milestone> _milestones = [];
  final Set<String> _unlockedRewardIds = {};
  String? _equippedApronId;

  // Stub Inventory
  final List<RewardItem> allRewards = [
    RewardItem(id: 'apron_basic', type: RewardType.apron, name: 'Basic Canvas', unlockCost: 0),
    RewardItem(id: 'apron_chef', type: RewardType.apron, name: 'Head Chef', unlockCost: 100),
    RewardItem(id: 'badge_first_cook', type: RewardType.badge, name: 'First Cook', unlockedByMilestoneCode: 'FIRST_COOK'),
  ];
  
  KitchenCredRepository() {
      // Default unlock
      _unlockedRewardIds.add('apron_basic');
      _equippedApronId = 'apron_basic';
  }

  int get totalScore => _ledger.fold(0, (sum, item) => sum + item.amount);
  List<Milestone> get myMilestones => List.unmodifiable(_milestones);
  String? get equippedApronId => _equippedApronId;
  
  bool isRewardUnlocked(String id) => _unlockedRewardIds.contains(id);

  void addEntry({required String userId, required KitchenCredReason reason}) {
     // Anti-farming checks could go here (e.g. daily caps)
     // For MVP, just add.
     final amount = KitchenCredLedgerEntry.getAmountFor(reason);
     _ledger.add(KitchenCredLedgerEntry(userId: userId, reason: reason, amount: amount));
     checkMilestones(); // Check if new score triggers anything
     notifyListeners();
  }
  
  void unlockReward(String rewardId) {
     final reward = allRewards.firstWhere((r) => r.id == rewardId);
     if (reward.unlockCost > 0 && totalScore >= reward.unlockCost) {
         // Deduct? Prompt says 'Spend Kitchen Cred OR milestone'. 
         // Usually 'Spend' implies losing points. But 'Ledger' implies history.
         // Let's assume points are currency. 
         // BUT prompt says 'Kitchen Cred usage (quiet, optional)'. 
         // Let's implement spending.
         // Actually, typically Cred is lifetime score, but 'Spend' implies currency.
         // Let's assume we track 'Spendable' vs 'Lifetime'. Ideally separation.
         // For simplistic MVP, we check lifetime total or just check balance.
         // Let's assume simple: Total Score is spending power for now, but to avoid deflation feeling,
         // maybe just check if they HAVE enough, but don't deduct? 
         // Prompt: "Spend Kitchen Cred". So we probably deduct from a 'Balance'.
         // Let's add 'spent' to ledger? Or just track spent separately.
         // I'll make it non-deductive for now ("Unlock at X Cred") to match "Game Night" friendly vibes?
         // Quote: "UnlockCost (Kitchen Cred)". 
         // Let's implement as "Unlock Requirement" rather than Currency to avoid 'farming' pressure. 
         // Wait, prompt says "Spend". I will subtract a negative entry to ledger "Reward Unlocked".
         _ledger.add(KitchenCredLedgerEntry(userId: 'me', reason: KitchenCredReason.addNote, amount: -reward.unlockCost)); // Hack reason
         _unlockedRewardIds.add(rewardId);
         notifyListeners();
     } else if (reward.unlockedByMilestoneCode != null) {
         if (_milestones.any((m) => m.code == reward.unlockedByMilestoneCode)) {
             _unlockedRewardIds.add(rewardId);
             notifyListeners();
         }
     }
  }

  void equipApron(String id) {
    if (_unlockedRewardIds.contains(id)) {
      _equippedApronId = id;
      notifyListeners();
    }
  }

  void checkMilestones() {
      // Stub Logic
      // Check if FIRST_NOTE done
      if (_ledger.any((e) => e.reason == KitchenCredReason.addNote) && !_hasMilestone('FIRST_NOTE')) {
          _addMilestone('FIRST_NOTE', 'Noter', 'Added a helpful note.');
      }
      // Check score for general
  }
  
  bool _hasMilestone(String code) => _milestones.any((m) => m.code == code);
  
  void _addMilestone(String code, String title, String desc) {
      _milestones.add(Milestone(
          id: Uuid().v4(), 
          code: code, 
          title: title, 
          description: desc, 
          achievedAt: DateTime.now()
      ));
      notifyListeners(); 
  }
}
