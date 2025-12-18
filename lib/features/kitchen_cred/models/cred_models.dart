import 'package:uuid/uuid.dart';

enum KitchenCredReason {
  addRecipe,
  addNote,
  addSuggestion,
  addPhoto,
  suggestionAccepted, // Bonus
  noteHelpful,        // Bonus
  photoHelpful,       // Bonus
}

class KitchenCredLedgerEntry {
  final String id;
  final String userId;
  final KitchenCredReason reason;
  final int amount;
  final DateTime createdAt;

  KitchenCredLedgerEntry({
    String? id,
    required this.userId,
    required this.reason,
    required this.amount,
    DateTime? createdAt,
  }) : id = id ?? const Uuid().v4(),
       createdAt = createdAt ?? DateTime.now();
       
  static int getAmountFor(KitchenCredReason reason) {
    switch (reason) {
      case KitchenCredReason.addRecipe: return 30;
      case KitchenCredReason.addNote: return 10;
      case KitchenCredReason.addSuggestion: return 15;
      case KitchenCredReason.addPhoto: return 20;
      case KitchenCredReason.suggestionAccepted: return 30;
      case KitchenCredReason.noteHelpful: return 15;
      case KitchenCredReason.photoHelpful: return 20;
    }
  }
}

class Milestone {
  final String id;
  final String code; // e.g. FIRST_NOTE
  final String title;
  final String description;
  final DateTime achievedAt;
  
  Milestone({
    required this.id, 
    required this.code, 
    required this.title, 
    required this.description,
    required this.achievedAt
  });
}

enum RewardType { apron, accessory, badge }

class RewardItem {
  final String id;
  final RewardType type;
  final String name;
  final int unlockCost; // 0 if milestone only
  final String? unlockedByMilestoneCode; // null if cost only
  
  RewardItem({
    required this.id,
    required this.type,
    required this.name,
    this.unlockCost = 0,
    this.unlockedByMilestoneCode,
  });
}
