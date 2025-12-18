import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:cookie_bookie/features/groups/models/group_models.dart';

class ShareRepository extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Stream of grants for a specific recipe
  Stream<List<ShareGrant>> getGrantsForRecipe(String recipeId) {
    return _firestore.collection('shares')
        .where('recipeId', isEqualTo: recipeId)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => _fromDoc(doc)).toList());
  }

  // Stream of recipe IDs shared WITH a user (directly or via group)
  // This is complex in Firestore.
  // Method 1: Query 'shares where targetId = userId'
  // Method 2: Query 'shares where targetId in [groupIds]' (requires list of groups)
  // MVP: Client-side listening to "my direct shares". Group shares logic might be separate or managed by UI.
  // Simpler: _myDirectShares, but we need to return recipe IDs.

  Future<List<String>> getSharedRecipeIdsForUser(String userId, List<String> myGroupIds) async {
    // 1. Direct shares
    final directQuery = await _firestore.collection('shares')
        .where('targetId', isEqualTo: userId)
        .get();
        
    final ids = directQuery.docs.map((d) => d.data()['recipeId'] as String).toSet();

    // 2. Group shares (if any groups)
    if (myGroupIds.isNotEmpty) {
      // split into batches of 10 if many groups, but MVP assumes < 10
      final groupQuery = await _firestore.collection('shares')
          .where('targetId', whereIn: myGroupIds)
          .where('targetType', isEqualTo: ShareTargetType.group.index) 
          .get();
      ids.addAll(groupQuery.docs.map((d) => d.data()['recipeId'] as String));
    }
    
    return ids.toList();
  }

  Future<void> shareRecipe({
    required String recipeId,
    required ShareTargetType targetType,
    required String targetId,
    required ShareRole role,
  }) async {
    // Check if already exists?
    // For MVP, just add. Firestore auto-id.
    await _firestore.collection('shares').add({
      'recipeId': recipeId,
      'targetType': targetType.index,
      'targetId': targetId,
      'role': role.index,
      'createdAt': FieldValue.serverTimestamp(),
    });
    // No notify needed if using streams.
  }

  Future<void> revokeAccess(String grantId) async {
    await _firestore.collection('shares').doc(grantId).delete();
  }
  
  ShareGrant _fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ShareGrant(
      id: doc.id,
      recipeId: data['recipeId'],
      targetType: ShareTargetType.values[data['targetType'] ?? 0],
      targetId: data['targetId'],
      role: ShareRole.values[data['role'] ?? 0],
      sharedBy: data['sharedBy'] ?? 'unknown',
    );
  }
}
