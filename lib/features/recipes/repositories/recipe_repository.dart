import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:cookie_bookie/features/recipes/models/recipe.dart';

class RecipeRepository extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<Recipe>> getMyRecipes(String userId) {
    return _firestore
        .collection('recipes')
        .where('ownerId', isEqualTo: userId)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Recipe.fromFirestore(doc))
            .where((r) => !r.isDraft) // Filter out drafts
            .toList());
  }

  Future<List<Recipe>> fetchOwnedRecipes(String userId) async {
     final snapshot = await _firestore.collection('recipes')
        .where('ownerId', isEqualTo: userId)
        .get();
     return snapshot.docs.map((doc) => Recipe.fromFirestore(doc)).toList();
  }

  Future<void> createRecipe(Recipe recipe) async {
    await _firestore.collection('recipes').doc(recipe.id).set(recipe.toMap());
  }
  
  Future<void> updateRecipe(String id, Map<String, dynamic> data) async {
    await _firestore.collection('recipes').doc(id).update({
      ...data,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteRecipe(String id) async {
    await _firestore.collection('recipes').doc(id).delete();
  }
  
  Future<Recipe?> getRecipe(String id) async {
    final doc = await _firestore.collection('recipes').doc(id).get();
    if (doc.exists) {
      return Recipe.fromFirestore(doc);
    }
    return null;
  }
  
  // --- Group Feeds ---
  
  Future<List<Recipe>> fetchGroupRecipes(List<String> groupIds, {int limit = 5}) async {
    if (groupIds.isEmpty) return [];
    
    // Firestore 'in' limit is 10. For MVP assuming < 10 groups.
    try {
      final snapshot = await _firestore.collection('recipes')
          .where('groupId', whereIn: groupIds.take(10).toList())
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .get();
      return snapshot.docs.map((doc) => Recipe.fromFirestore(doc)).toList();
    } catch (e) {
      debugPrint("Error fetching group recipes: $e");
      return [];
    }
  }

  Future<List<ActivityItem>> fetchRecentGroupActivity(List<String> groupIds) async {
     if (groupIds.isEmpty) return [];
     
     final limitedGroups = groupIds.take(10).toList();
     List<ActivityItem> items = [];
     
     try {
       // 1. Notes
       final notesSnap = await _firestore.collectionGroup('notes')
           .where('groupId', whereIn: limitedGroups)
           .orderBy('createdAt', descending: true)
           .limit(5)
           .get();
           
       for (var doc in notesSnap.docs) {
          items.add(ActivityItem(
            id: doc.id,
            type: ActivityType.note,
            title: doc.data()['body'] ?? 'New Note',
            subtitle: doc.data()['recipeTitle'] ?? '', // Assuming denormalized or just generic
            timestamp: (doc.data()['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
            groupId: doc.data()['groupId'],
            recipeId: doc.reference.parent.parent?.id ?? '',
          ));
       }
       
       // 2. Suggestions
       final suggSnap = await _firestore.collectionGroup('suggestions')
           .where('groupId', whereIn: limitedGroups)
           .orderBy('createdAt', descending: true)
           .limit(5)
           .get();
           
        for (var doc in suggSnap.docs) {
          items.add(ActivityItem(
            id: doc.id,
            type: ActivityType.suggestion,
            title: "Suggestion: ${doc.data()['proposedValue'] ?? 'Change'}",
            subtitle: doc.data()['recipeTitle'] ?? '',
            timestamp: (doc.data()['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
            groupId: doc.data()['groupId'],
            recipeId: doc.reference.parent.parent?.id ?? '',
          ));
       }
       
       // Sort & Limit
       items.sort((a, b) => b.timestamp.compareTo(a.timestamp));
       return items.take(5).toList();
       
     } catch (e) {
       debugPrint("Error fetching activity: $e");
       return [];
     }
  }


  // --- Drafts ---
  
  Stream<List<Recipe>> getDrafts(String userId) {
    return _firestore
        .collection('recipes')
        .where('ownerId', isEqualTo: userId)
        .where('isDraft', isEqualTo: true)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => Recipe.fromFirestore(doc)).toList());
  }

  // --- Advanced Query ---
  
  Future<List<Recipe>> fetchQueryRecipes({
    required String? ownerId, // If set, "My Recipes"
    List<String>? groupIds,   // If set (and no specific), "All Groups"
    String? specificGroupId,  // If set, "Specific Group"
    List<String>? categories,
    List<String>? tags,
    String? searchQuery,
    bool includeDrafts = false,
  }) async {
    try {
      Query query = _firestore.collection('recipes');

      // 1. Scoping
      if (ownerId != null) {
        query = query.where('ownerId', isEqualTo: ownerId);
      } else if (specificGroupId != null) {
        query = query.where('groupId', isEqualTo: specificGroupId);
      } else if (groupIds != null && groupIds.isNotEmpty) {
        // Limit 10 due to Firestore restriction
        query = query.where('groupId', whereIn: groupIds.take(10).toList());
      } else {
        // Fallback: Empty or all (shouldn't happen in this logic)
        return [];
      }
      
      // 2. Ordering
      query = query.orderBy('updatedAt', descending: true);
      
      // 3. Execution (Client-side filtering for MVP rest)
      final snapshot = await query.limit(50).get(); // Limit 50 for MVP "page"
      
      var recipes = snapshot.docs.map((doc) => Recipe.fromFirestore(doc)).toList();
      
      // Filter Drafts (Default: Hide drafts unless explicitly asked or owned scope logic differs)
      if (!includeDrafts) {
        recipes = recipes.where((r) => !r.isDraft).toList();
      }
      
      // 4. In-Memory Filtering
      if (categories != null && categories.isNotEmpty) {
        recipes = recipes.where((r) => r.categories.any((c) => categories.contains(c['name']))).toList();
      }
      
      if (tags != null && tags.isNotEmpty) {
        recipes = recipes.where((r) => r.tags.any((t) => tags.contains(t['name']))).toList(); // Check TagRef names or normalized
      }
      
      if (searchQuery != null && searchQuery.isNotEmpty) {
        final q = searchQuery.toLowerCase();
        recipes = recipes.where((r) {
           final titleMatch = r.title.toLowerCase().contains(q);
           final ingredientMatch = r.ingredients.any((i) => (i['text'] as String).toLowerCase().contains(q));
           return titleMatch || ingredientMatch;
        }).toList();
      }
      
      return recipes;
      
    } catch (e) {
      debugPrint("Error in fetchQueryRecipes: $e");
      return [];
    }
  }
}



enum ActivityType { note, suggestion, recipe }

class ActivityItem {
  final String id;
  final ActivityType type;
  final String title;
  final String subtitle;
  final DateTime timestamp;
  final String groupId;
  final String recipeId;
  
  ActivityItem({
    required this.id, 
    required this.type, 
    required this.title, 
    required this.subtitle, 
    required this.timestamp,
    required this.groupId,
    required this.recipeId,
  });
}
