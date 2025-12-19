import 'package:cloud_firestore/cloud_firestore.dart';

class Recipe {
  final String id;
  final String ownerId;
  final String? groupId; // Null if personal, set if owned by group
  final String title;
  final String description;
  final int yieldAmount;
  final String yieldUnit; // "cookies", "servings"
  final int prepTimeMinutes;
  final int cookTimeMinutes;
  final int ovenTemp;
  final String ovenUnit; // "F", "C"
  
  // Stored as simple maps for MVP
  final List<Map<String, dynamic>> ingredients; 
 
  final List<Map<String, dynamic>> steps;
  
  // Organization (Stored as usage snapshots)
  final List<Map<String, dynamic>> categories;
  final List<Map<String, dynamic>> tags;
  
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isDraft;

  Recipe({
    required this.id,
    required this.ownerId,
    this.groupId,
    required this.title,
    required this.description,
    required this.yieldAmount,
    required this.yieldUnit,
    required this.prepTimeMinutes,
    required this.cookTimeMinutes,
    required this.ovenTemp,
    required this.ovenUnit,
    required this.ingredients,
    required this.steps,
    this.categories = const [],
    this.tags = const [],
    required this.createdAt,
    required this.updatedAt,
    this.isDraft = true,
  });

  factory Recipe.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Recipe(
      id: doc.id,
      ownerId: data['ownerId'] ?? '',
      groupId: data['groupId'], // Nullable
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      yieldAmount: data['yieldAmount'] ?? 0,
      yieldUnit: data['yieldUnit'] ?? 'cookies',
      prepTimeMinutes: data['prepTimeMinutes'] ?? 0,
      cookTimeMinutes: data['cookTimeMinutes'] ?? 0,
      ovenTemp: data['ovenTemp'] ?? 350,
      ovenUnit: data['ovenUnit'] ?? 'F',
      ingredients: List<Map<String, dynamic>>.from(data['ingredients'] ?? []),
      steps: List<Map<String, dynamic>>.from(data['steps'] ?? []),
      categories: List<Map<String, dynamic>>.from(data['categories'] ?? []),
      tags: List<Map<String, dynamic>>.from(data['tags'] ?? []),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isDraft: data['isDraft'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'ownerId': ownerId,
      'groupId': groupId,
      'title': title,
      'description': description,
      'yieldAmount': yieldAmount,
      'yieldUnit': yieldUnit,
      'prepTimeMinutes': prepTimeMinutes,
      'cookTimeMinutes': cookTimeMinutes,
      'ovenTemp': ovenTemp,
      'ovenUnit': ovenUnit,
      'ingredients': ingredients,
      'steps': steps,
      'categories': categories,
      'tags': tags,
      'createdAt': FieldValue.serverTimestamp(), // Use server timestamp on create
      'updatedAt': FieldValue.serverTimestamp(),
      'isDraft': isDraft,
    };
  }
}
