import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';

enum VocabularyScope { global, group }
enum TagSource { manual, fork, import, adopted, system }
enum TagVisibility { private, groups, public }

// --- References (Snapshot on Recipe) ---

class CategoryRef extends Equatable {
  final String id;
  final String name; 
  final VocabularyScope scope;

  const CategoryRef({
    required this.id,
    required this.name,
    required this.scope,
  });

  factory CategoryRef.fromMap(Map<String, dynamic> map) {
    return CategoryRef(
      id: map['id'] as String,
      name: map['name'] as String,
      scope: VocabularyScope.values.byName(map['scope'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'scope': scope.name,
    };
  }

  @override
  List<Object?> get props => [id, scope];
}

class TagRef extends Equatable {
  final String ownerId;
  final String tagId;
  final String name;
  final String normalizedName;

  const TagRef({
    required this.ownerId,
    required this.tagId,
    required this.name,
    required this.normalizedName,
  });

  factory TagRef.fromMap(Map<String, dynamic> map) {
    return TagRef(
      ownerId: map['ownerId'] ?? '',
      tagId: map['tagId'] ?? '',
      name: map['name'] ?? '',
      normalizedName: map['normalizedName'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'ownerId': ownerId,
      'tagId': tagId,
      'name': name,
      'normalizedName': normalizedName,
    };
  }

  @override
  List<Object?> get props => [ownerId, tagId, normalizedName];
}

// --- Entities ---

class Category extends Equatable {
  final String id;
  final String name;
  final String normalizedName;
  final String? parentId;
  final List<String> pathIds; // Ancestors + Self
  final List<String> pathNames; // Optional display path
  final int depth;
  final VocabularyScope scope;
  final String? groupId;
  final bool locked;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String createdBy;

  const Category({
    required this.id,
    required this.name,
    required this.normalizedName,
    this.parentId,
    required this.pathIds,
    required this.pathNames,
    required this.depth,
    required this.scope,
    this.groupId,
    this.locked = false,
    required this.createdAt,
    required this.updatedAt,
    required this.createdBy,
  });

  factory Category.create({
    required String name,
    required VocabularyScope scope,
    String? parentId,
    List<String> ancestorIds = const [],
    List<String> ancestorNames = const [],
    String? groupId,
    required String createdBy,
    bool locked = false,
  }) {
    final id = const Uuid().v4();
    return Category(
      id: id,
      name: name,
      normalizedName: name.trim().toLowerCase(),
      parentId: parentId,
      pathIds: [...ancestorIds, id],
      pathNames: [...ancestorNames, name],
      depth: ancestorIds.length,
      scope: scope,
      groupId: groupId,
      locked: locked,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      createdBy: createdBy,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'normalizedName': normalizedName,
      'parentId': parentId,
      'pathIds': pathIds,
      'pathNames': pathNames,
      'depth': depth,
      'scope': scope.name,
      'groupId': groupId,
      'locked': locked,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'createdBy': createdBy,
    };
  }
  
  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'],
      name: map['name'],
      normalizedName: map['normalizedName'],
      parentId: map['parentId'],
      pathIds: List<String>.from(map['pathIds'] ?? []),
      pathNames: List<String>.from(map['pathNames'] ?? []),
      depth: map['depth'] ?? 0,
      scope: VocabularyScope.values.byName(map['scope']),
      groupId: map['groupId'],
      locked: map['locked'] ?? false,
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
      createdBy: map['createdBy'],
    );
  }

  @override
  List<Object?> get props => [id, pathIds, scope, groupId];
}

class Tag extends Equatable {
  final String id;
  final String name;
  final String normalizedName;
  final String ownerId; // Namespace owner
  final TagSource source;
  final String? sourceRecipeId; // If fork/adopted
  final TagVisibility visibility;
  final int usageCount;
  final DateTime createdAt;

  const Tag({
    required this.id,
    required this.name,
    required this.normalizedName,
    required this.ownerId,
    this.source = TagSource.manual,
    this.sourceRecipeId,
    this.visibility = TagVisibility.groups,
    this.usageCount = 0,
    required this.createdAt,
  });

  factory Tag.create({
    required String name,
    required String ownerId,
    TagSource source = TagSource.manual,
    String? sourceRecipeId,
    TagVisibility visibility = TagVisibility.groups,
  }) {
    return Tag(
      id: const Uuid().v4(),
      name: name,
      normalizedName: name.trim().toLowerCase(),
      ownerId: ownerId,
      source: source,
      sourceRecipeId: sourceRecipeId,
      visibility: visibility,
      usageCount: 0,
      createdAt: DateTime.now(),
    );
  }
  
   Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'normalizedName': normalizedName,
      'ownerId': ownerId,
      'source': source.name,
      'sourceRecipeId': sourceRecipeId,
      'visibility': visibility.name,
      'usageCount': usageCount,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Tag.fromMap(Map<String, dynamic> map) {
    return Tag(
      id: map['id'],
      name: map['name'],
      normalizedName: map['normalizedName'],
      ownerId: map['ownerId'],
      source: TagSource.values.byName(map['source']),
      sourceRecipeId: map['sourceRecipeId'],
      visibility: TagVisibility.values.byName(map['visibility'] ?? 'groups'),
      usageCount: map['usageCount'] ?? 0,
      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  @override
  List<Object?> get props => [id, normalizedName, ownerId];
}

// Group Index Entry
class TagIndexEntry {
  final String normalizedName;
  final String displayName;
  final int recipeCount;
  final DateTime updatedAt;

  const TagIndexEntry({
    required this.normalizedName,
    required this.displayName,
    this.recipeCount = 0,
    required this.updatedAt,
  });
  
  factory TagIndexEntry.fromMap(Map<String, dynamic> map) {
    return TagIndexEntry(
      normalizedName: map['normalizedName'],
      displayName: map['displayName'],
      recipeCount: map['recipeCount'] ?? 0,
      updatedAt: DateTime.parse(map['updatedAt']),
    );
  }
}
