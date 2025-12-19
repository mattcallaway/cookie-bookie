import 'package:cookie_bookie/features/organization/models/vocab_models.dart';
import 'package:cookie_bookie/features/organization/repositories/vocab_repository.dart';

class TagService {
  final VocabRepository _repo;

  TagService(this._repo);

  /// Helper to get a TagRef for a user.
  /// If the user already owns a tag with this name, return ref to it.
  /// If not, create it as an 'adopted' tag.
  Future<TagRef> adoptTag(String uid, String tagName, {String? originalTagId}) async {
    final normalized = tagName.trim().toLowerCase();
    
    // 1. Fetch user's existing tags to check for match
    // Optimization: In real app, might want to cache this or query for single match
    final userTags = await _repo.fetchUserTags(uid);
    
    final existing = userTags.any((t) => t.normalizedName == normalized) 
        ? userTags.firstWhere((t) => t.normalizedName == normalized) 
        : null;

    if (existing != null) {
      return TagRef(
        ownerId: uid, 
        tagId: existing.id, 
        name: existing.name, 
        normalizedName: existing.normalizedName
      );
    }
    
    // 2. Create new adopted tag
    final newTag = Tag.create(
      name: tagName,
      ownerId: uid,
      source: TagSource.adopted,
      sourceRecipeId: null, // Could pass this if relevant
    );
    
    await _repo.createUserTag(uid, newTag);
    
    return TagRef(
      ownerId: uid,
      tagId: newTag.id,
      name: newTag.name,
      normalizedName: newTag.normalizedName,
    );
  }

  /// Create a fresh manual tag
  Future<TagRef> createManualTag(String uid, String tagName) async {
    final newTag = Tag.create(
      name: tagName,
      ownerId: uid,
      source: TagSource.manual,
    );
     await _repo.createUserTag(uid, newTag);
     return TagRef(
      ownerId: uid,
      tagId: newTag.id,
      name: newTag.name,
      normalizedName: newTag.normalizedName,
    );
  }
}
