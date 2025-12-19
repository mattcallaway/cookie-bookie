import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cookie_bookie/features/organization/models/vocab_models.dart';

class VocabRepository {
  final FirebaseFirestore _firestore;

  VocabRepository({FirebaseFirestore? firestore}) 
      : _firestore = firestore ?? FirebaseFirestore.instance;

  // --- Categories ---

  Future<List<Category>> fetchGlobalCategories() async {
    final snap = await _firestore
        .collection('categories')
        .where('scope', isEqualTo: 'global')
        .orderBy('name')
        .get();
        
    return snap.docs.map((d) => Category.fromMap(d.data())).toList();
  }

  Future<List<Category>> fetchGroupCategories(String groupId) async {
    final snap = await _firestore
        .collection('groups')
        .doc(groupId)
        .collection('categories')
        .orderBy('name')
        .get();
        
    return snap.docs.map((d) => Category.fromMap(d.data())).toList();
  }
  
  Future<void> createGlobalCategory(Category category) async {
    await _firestore.collection('categories').doc(category.id).set(category.toMap());
  }
  
  Future<void> createGroupCategory(String groupId, Category category) async {
    await _firestore
        .collection('groups')
        .doc(groupId)
        .collection('categories')
        .doc(category.id)
        .set(category.toMap());
  }

  // --- Personal Tags ---

  Future<List<Tag>> fetchUserTags(String uid) async {
    final snap = await _firestore
        .collection('users')
        .doc(uid)
        .collection('tags')
        .orderBy('usageCount', descending: true)
        .get();
        
    return snap.docs.map((d) => Tag.fromMap(d.data())).toList();
  }
  
  Future<void> createUserTag(String uid, Tag tag) async {
    await _firestore
        .collection('users')
        .doc(uid)
        .collection('tags')
        .doc(tag.id)
        .set(tag.toMap());
  }
  
  // --- Group Tag Index (Read-Only for autocomplete) ---
  
  Future<List<TagIndexEntry>> fetchGroupTagIndex(String groupId) async {
    final snap = await _firestore
        .collection('groups')
        .doc(groupId)
        .collection('tag_index')
        .orderBy('recipeCount', descending: true)
        .limit(50) // Reasonable limit for suggestions
        .get();
        
    return snap.docs.map((d) => TagIndexEntry.fromMap(d.data())).toList();
  }
  
  // --- Seeding Helpers ---
  
  Future<void> batchCreateGlobalCategories(List<Category> categories) async {
    final batch = _firestore.batch();
    for (final c in categories) {
      batch.set(_firestore.collection('categories').doc(c.id), c.toMap());
    }
    await batch.commit();
  }
  
  // For seeding system tags, we treat them as tags owned by 'system' user
  Future<void> batchCreateSystemTags(List<Tag> tags) async {
     final batch = _firestore.batch();
    for (final t in tags) {
      // Assuming 'system' user path
      batch.set(
        _firestore.collection('users').doc('system').collection('tags').doc(t.id), 
        t.toMap()
      );
    }
    await batch.commit();
  }
}
