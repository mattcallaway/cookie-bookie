import 'package:uuid/uuid.dart';

enum ShareRole { viewer, contributor, editor }
enum ShareTargetType { user, group }

class UserStub {
  final String id;
  final String displayName;
  
  UserStub({required this.id, required this.displayName});
}

class Group {
  final String id;
  String name;
  String description;
  final String createdBy; // User ID
  final List<UserStub> members;
  final DateTime createdAt;

  Group({
    String? id,
    required this.name,
    this.description = '',
    required this.createdBy,
    List<UserStub>? members,
    DateTime? createdAt,
  }) : 
    id = id ?? const Uuid().v4(),
    members = members ?? [],
    createdAt = createdAt ?? DateTime.now();

  // For stubbing activity
  bool get hasNewActivity => false; 
}

class ShareGrant {
  final String id;
  final String recipeId;
  final String sharedBy; // User ID
  final ShareTargetType targetType;
  final String targetId; // Group ID or User ID
  final ShareRole role;
  final DateTime createdAt;
  final DateTime? revokedAt;

  ShareGrant({
    String? id,
    required this.recipeId,
    required this.sharedBy,
    required this.targetType,
    required this.targetId,
    this.role = ShareRole.viewer,
    DateTime? createdAt,
    this.revokedAt,
  }) : 
    id = id ?? const Uuid().v4(),
    createdAt = createdAt ?? DateTime.now();

  bool get isActive => revokedAt == null;
}
