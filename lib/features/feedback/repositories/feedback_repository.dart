import 'package:flutter/foundation.dart';
import 'package:cookie_bookie/features/feedback/models/feedback_models.dart';
import 'package:cookie_bookie/features/kitchen_cred/repositories/kitchen_cred_repository.dart';
import 'package:cookie_bookie/features/kitchen_cred/models/cred_models.dart';

class FeedbackRepository extends ChangeNotifier {
  final List<FeedbackEvent> _events = [];
  final KitchenCredRepository _credRepo; // Dependency to award points

  FeedbackRepository(this._credRepo);

  void toggleHelpful({
    required FeedbackTargetType targetType, 
    required String targetId, 
    required String actorId,
    required String authorId, // Needed to award points
  }) {
    if (actorId == authorId) return; // Anti-farming: No self-feedback

    final index = _events.indexWhere((e) => 
        e.type == FeedbackType.helpful && 
        e.targetId == targetId && 
        e.actorUserId == actorId
    );

    if (index != -1) {
      // Toggle OFF: Remove feedback
      _events.removeAt(index);
      // NOTE: We do NOT revoke points. Simpler "Game Night" vibe. 
      // Re-adding shouldn't double dip though.
    } else {
      // Toggle ON: Add feedback
      _events.add(FeedbackEvent(
        type: FeedbackType.helpful, 
        targetType: targetType, 
        targetId: targetId, 
        actorUserId: actorId
      ));
      
      // Award Points to Author
      KitchenCredReason reason = KitchenCredReason.noteHelpful;
      if (targetType == FeedbackTargetType.photo) reason = KitchenCredReason.photoHelpful;
      if (targetType == FeedbackTargetType.suggestion) reason = KitchenCredReason.suggestionAccepted;

      // Check if already awarded for this specific item (advanced anti-farming)
      // For MVP, letting it slide or trusting CredRepo logic.
      _credRepo.addEntry(userId: authorId, reason: reason);
    }
    notifyListeners();
  }

  bool isHelpful(String targetId, String actorId) {
    return _events.any((e) => 
      e.type == FeedbackType.helpful && 
      e.targetId == targetId && 
      e.actorUserId == actorId
    );
  }
  
  int getHelpfulCount(String targetId) {
    return _events.where((e) => e.type == FeedbackType.helpful && e.targetId == targetId).length;
  }
}
