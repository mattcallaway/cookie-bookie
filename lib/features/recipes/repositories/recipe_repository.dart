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
        .map((snapshot) => snapshot.docs.map((doc) => Recipe.fromFirestore(doc)).toList());
  }

  Future<List<Recipe>> fetchOwnedRecipes(String userId) async {
     final snapshot = await _firestore.collection('recipes')
        .where('ownerId', isEqualTo: userId)
        .get();
     return snapshot.docs.map((doc) => Recipe.fromFirestore(doc)).toList();
  }

  Future<void> createRecipe(Recipe recipe) async {
    await _firestore.collection('recipes').add(recipe.toMap());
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
}
