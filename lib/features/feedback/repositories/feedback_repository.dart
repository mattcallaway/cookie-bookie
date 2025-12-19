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
        .get();

     // Find existing 'Helpful' vote (handle both int and String legacy)
     final existingDocs = query.docs.where((doc) {
        final data = doc.data();
        final typeVal = data['type'];
        if (typeVal is int) return typeVal == FeedbackType.helpful.index;
        if (typeVal is String) return typeVal == FeedbackType.helpful.name;
        return false;
     }).toList();

     if (existingDocs.isNotEmpty) {
        // Toggle OFF: delete
        for (var doc in existingDocs) {
           await doc.reference.delete();
        }
     } else {
        // Toggle ON
        await _firestore.collection('feedback').add({
           'type': FeedbackType.helpful.name, // Store as String
           'targetType': targetType.name, // Store as String
           'targetId': targetId,
           'actorUserId': actorUserId,
           'createdAt': FieldValue.serverTimestamp()
        });
        
        // Award points to AUTHOR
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
        type: _parseEnum(data['type'], FeedbackType.values),
        targetType: _parseEnum(data['targetType'], FeedbackTargetType.values),
        targetId: data['targetId'],
        actorUserId: data['actorUserId'],
        createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now()
      );
  }

  T _parseEnum<T extends Enum>(dynamic value, List<T> values) {
    if (value is int) {
      if (value >= 0 && value < values.length) return values[value];
    } else if (value is String) {
      try {
        return values.byName(value);
      } catch (_) {
        // Fallback or ignore
      }
    }
    return values.first; // Default fallback
  }
}
