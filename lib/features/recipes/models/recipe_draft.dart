import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

class RecipeDraft {
  final String id;
  String title;
  List<IngredientDraft> ingredients;
  List<StepDraft> steps;
  
  // Cook Settings
  int servings;
  String? prepTime; // e.g., "15 min"
  String? cookTime; // e.g., "45 min"
  String? ovenTemp; // e.g., "350°F"
  String sensitivity; // "Very forgiving", "Medium", "Timing matters"
  
  String notes;
  
  // Internal State
  DateTime lastModified;

  RecipeDraft({
    String? id,
    this.title = '',
    List<IngredientDraft>? ingredients,
    List<StepDraft>? steps,
    this.servings = 4,
    this.prepTime,
    this.cookTime,
    this.ovenTemp,
    this.sensitivity = 'Medium',
    this.notes = '',
    DateTime? lastModified,
  }) : 
    id = id ?? const Uuid().v4(),
    ingredients = ingredients ?? [IngredientDraft(), IngredientDraft()], // Start with 2 empty
    steps = steps ?? [StepDraft(), StepDraft()], // Start with 2 empty
    lastModified = lastModified ?? DateTime.now();

  RecipeDraft copyWith({
    String? title,
    List<IngredientDraft>? ingredients,
    List<StepDraft>? steps,
    int? servings,
    String? prepTime,
    String? cookTime,
    String? ovenTemp,
    String? sensitivity,
    String? notes,
    DateTime? lastModified,
  }) {
    return RecipeDraft(
      id: id,
      title: title ?? this.title,
      ingredients: ingredients ?? this.ingredients.map((e) => e.copy()).toList(),
      steps: steps ?? this.steps.map((e) => e.copy()).toList(),
      servings: servings ?? this.servings,
      prepTime: prepTime ?? this.prepTime,
      cookTime: cookTime ?? this.cookTime,
      ovenTemp: ovenTemp ?? this.ovenTemp,
      sensitivity: sensitivity ?? this.sensitivity,
      notes: notes ?? this.notes,
      lastModified: lastModified ?? this.lastModified,
    );
  }
}

class IngredientDraft {
  final String id;
  String text;
  String? amount;
  String? prepNote; // checked vs whole etc.
  bool isHeader; // For section headers

  IngredientDraft({
    String? id,
    this.text = '',
    this.amount,
    this.prepNote,
    this.isHeader = false,
  }) : id = id ?? const Uuid().v4();

  IngredientDraft copy() {
    return IngredientDraft(
      id: id, // Keep ID
      text: text,
      amount: amount,
      prepNote: prepNote,
      isHeader: isHeader,
    );
  }
}

class StepDraft {
  final String id;
  String text;
  
  // Helpers
  String? timerDuration; // "10 min"
  String? heatLevel; // "Low Flame", "350°F"
  String? prepAction; // "Chop"
  
  StepDraft({
    String? id,
    this.text = '',
    this.timerDuration,
    this.heatLevel,
    this.prepAction,
  }) : id = id ?? const Uuid().v4();

  StepDraft copy() {
    return StepDraft(
      id: id,
      text: text,
      timerDuration: timerDuration,
      heatLevel: heatLevel,
      prepAction: prepAction,
    );
  }
}
