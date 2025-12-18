import 'package:flutter/foundation.dart';
import 'package:cookie_bookie/features/groups/models/group_models.dart';

class ShareRepository extends ChangeNotifier {
  final List<ShareGrant> _grants = [];

  List<ShareGrant> getGrantsForRecipe(String recipeId) {
    return _grants.where((g) => g.recipeId == recipeId && g.isActive).toList();
  }
  
  List<String> getSharedRecipeIdsForUser(String userId, List<String> groupIds) {
    // Find grants targeting this user OR groups they are in
    return _grants.where((g) {
      if (!g.isActive) return false;
      if (g.targetType == ShareTargetType.user && g.targetId == userId) return true;
      if (g.targetType == ShareTargetType.group && groupIds.contains(g.targetId)) return true;
      return false;
    }).map((g) => g.recipeId).toList();
  }

  void shareRecipe({
    required String recipeId,
    required String sharedBy,
    required ShareTargetType targetType,
    required String targetId,
    required ShareRole role,
  }) {
    // Check if already shared, if so update capability?
    // For stub simplicity, valid additive.
    _grants.add(ShareGrant(
      recipeId: recipeId,
      sharedBy: sharedBy,
      targetType: targetType,
      targetId: targetId,
      role: role,
    ));
    notifyListeners();
  }

  void revokeAccess(String grantId) {
    final index = _grants.indexWhere((g) => g.id == grantId);
    if (index != -1) {
      final old = _grants[index];
      _grants[index] = ShareGrant(
        id: old.id,
        recipeId: old.recipeId,
        sharedBy: old.sharedBy,
        targetType: old.targetType,
        targetId: old.targetId,
        role: old.role,
        createdAt: old.createdAt,
        revokedAt: DateTime.now(),
      );
      notifyListeners();
    }
  }
}
