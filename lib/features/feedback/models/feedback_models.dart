import 'package:uuid/uuid.dart';

enum FeedbackType { helpful, pinned, accepted }
enum FeedbackTargetType { note, photo, suggestion, recipe }

class FeedbackEvent {
  final String id;
  final FeedbackType type;
  final FeedbackTargetType targetType;
  final String targetId;
  final String actorUserId; // User GIVING feedback
  final DateTime createdAt;

  FeedbackEvent({
    String? id,
    required this.type,
    required this.targetType,
    required this.targetId,
    required this.actorUserId,
    DateTime? createdAt,
  }) : id = id ?? const Uuid().v4(),
       createdAt = createdAt ?? DateTime.now();
}
