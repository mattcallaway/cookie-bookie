import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:cookie_bookie/features/feedback/models/feedback_models.dart';
import 'package:cookie_bookie/features/kitchen_cred/repositories/kitchen_cred_repository.dart';
import 'package:cookie_bookie/features/kitchen_cred/models/cred_models.dart'; // Implied import for enum

class FeedbackRepository extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final KitchenCredRepository _credRepo;

  FeedbackRepository(this._credRepo);

  // Stream helpful status? Or just fetch on demand?
  // UI needs live "Helpful (3)". Stream is best.
  
  Stream<List<FeedbackEvent>> getFeedbackForTarget(String targetId) {
     return _firestore.collection('feedback')
       .where('targetId', isEqualTo: targetId)
       .snapshots()
       .map((s) => s.docs.map((d) => _fromDoc(d)).toList());
  }

  Future<List<FeedbackEvent>> fetchMyFeedback(String actorUserId) async {
     final snapshot = await _firestore.collection('feedback')
        .where('actorUserId', isEqualTo: actorUserId)
        .get();
     return snapshot.docs.map((d) => _fromDoc(d)).toList();
  }
  
  Future<void> toggleHelpful({
    required String targetId,
    required FeedbackTargetType targetType,
    required String actorUserId,
    required String targetAuthorId,
  }) async {
     if (actorUserId == targetAuthorId) return; // Anti-self-vote

     // check if already commented
     final query = await _firestore.collection('feedback')
        .where('targetId', isEqualTo: targetId)
        .where('actorUserId', isEqualTo: actorUserId)
        .where('type', isEqualTo: FeedbackType.helpful.index)
        .get();

     if (query.docs.isNotEmpty) {
        // Toggle OFF: delete
        for (var doc in query.docs) {
           await doc.reference.delete();
        }
        // Ideally remove points too? MVP: Points are permanent for now (Calm).
     } else {
        // Toggle ON
        await _firestore.collection('feedback').add({
           'type': FeedbackType.helpful.index,
           'targetType': targetType.index,
           'targetId': targetId,
           'actorUserId': actorUserId,
           'createdAt': FieldValue.serverTimestamp()
        });
        
        // Award points to AUTHOR
        // Note: Client-side logic for MVP, insecure but functional.
        await _credRepo.addEntry(userId: targetAuthorId, reason: KitchenCredReason.noteHelpful);
     }
  }

  bool isHelpful(List<FeedbackEvent> events, String userId) {
    return events.any((e) => e.type == FeedbackType.helpful && e.actorUserId == userId);
  }

  int getHelpfulCount(List<FeedbackEvent> events) {
    return events.where((e) => e.type == FeedbackType.helpful).length;
  }
  
  FeedbackEvent _fromDoc(DocumentSnapshot doc) {
      final data = doc.data() as Map<String, dynamic>;
      return FeedbackEvent(
        id: doc.id,
        type: FeedbackType.values[data['type']],
        targetType: FeedbackTargetType.values[data['targetType']],
        targetId: data['targetId'],
        actorUserId: data['actorUserId'],
        createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now()
      );
  }
}
