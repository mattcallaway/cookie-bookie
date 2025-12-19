import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'package:cookie_bookie/features/organization/models/vocab_models.dart';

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
  
  // Organization
  List<CategoryRef> categories;
  List<TagRef> tags;
  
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
    List<CategoryRef>? categories,
    List<TagRef>? tags,
    DateTime? lastModified,
  }) : 
    id = id ?? const Uuid().v4(),
    ingredients = ingredients ?? [IngredientDraft(), IngredientDraft()],
    steps = steps ?? [StepDraft(), StepDraft()],
    categories = categories ?? [],
    tags = tags ?? [],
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
    List<CategoryRef>? categories,
    List<TagRef>? tags,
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
      categories: categories ?? List.from(this.categories),
      tags: tags ?? List.from(this.tags),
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
  
  // Rich Data
  HeatData? heat;
  TimeData? timer;
  PrepData? prep;
  
  // Outputs created by this step
  List<String> outputs; 
  
  // Legacy / Helpers (Keep for now or map to new)
  String? get heatLevel => heat?.summary ?? _legacyHeat; 
  String? get timerDuration => timer?.summary ?? _legacyTimer;
  String? prepAction; // "Chop" - Keeping simple for now
  
  String? _legacyHeat;
  String? _legacyTimer;
  
  StepDraft({
    String? id,
    this.text = '',
    this.heat,
    this.timer,
    this.prep,
    List<String>? outputs,
    this.prepAction,
    String? legacyHeat,

    String? legacyTimer,
  }) : id = id ?? const Uuid().v4(),
       outputs = outputs ?? [],
       _legacyHeat = legacyHeat,
       _legacyTimer = legacyTimer;

  StepDraft copy() {
    return StepDraft(
      id: id,
      text: text,
      heat: heat?.copy(),
      timer: timer?.copy(),
      prep: prep?.copy(),
      outputs: List.from(outputs),
      prepAction: prepAction,
      legacyHeat: _legacyHeat,
      legacyTimer: _legacyTimer,
    );
  }
}

class StepOutputRef {
  final String stepId;
  final String output;
  StepOutputRef(this.stepId, this.output);
  
  Map<String, String> toMap() => {'stepId': stepId, 'output': output};
  factory StepOutputRef.fromMap(Map<String, dynamic> map) => 
      StepOutputRef(map['stepId'] ?? '', map['output'] ?? '');
}

class HeatData {
  double temperature;
  String unit; // "F" or "C"
  String? method; // "Roast"
  String category; // "Dry", "Wet", "Custom"
  bool isCustom;
  
  // References
  List<String> appliesToIngredients; // Ingredient IDs
  List<StepOutputRef> appliesToOutputs;
  List<String> appliesToCustom;

  HeatData({
    this.temperature = 350,
    this.unit = 'F',
    this.method,
    this.category = 'Dry',
    this.isCustom = false,
    List<String>? appliesToIngredients,
    List<StepOutputRef>? appliesToOutputs,
    List<String>? appliesToCustom,
  }) : appliesToIngredients = appliesToIngredients ?? [],
       appliesToOutputs = appliesToOutputs ?? [],
       appliesToCustom = appliesToCustom ?? [];
  
  HeatData copy() => HeatData(
    temperature: temperature,
    unit: unit,
    method: method,
    category: category,
    isCustom: isCustom,
    appliesToIngredients: List.from(appliesToIngredients),
    appliesToOutputs: AppliesToHelper.copyOutputs(appliesToOutputs),
    appliesToCustom: List.from(appliesToCustom),
  );
  
  String get summary {
    String tempStr = "${temperature.round()}°$unit";
    if (method != null) return "$method • $tempStr";
    return tempStr;
  }
}

class TimeData {
  int? durationSeconds;
  String? condition; // "Until golden"
  String? note;
  bool isCondition; 
  
  TimeData({
    this.durationSeconds,
    this.condition,
    this.note,
    this.isCondition = false,
  });
  
  TimeData copy() => TimeData(
    durationSeconds: durationSeconds,
    condition: condition,
    note: note,
    isCondition: isCondition
  );
  
  String get summary {
    if (isCondition && condition != null) return condition!;
    if (durationSeconds != null) {
      if (durationSeconds! < 60) return "${durationSeconds}s";
      return "${(durationSeconds! / 60).round()} min";
    }
    return "Time";
  }
}

class PrepData {
  // Legacy single-ref (deprecated but kept for now)
  String? ingredientId; 
  String? ingredientCustom;
  String? ingredientNameSnapshot; // Helper for display

  String? action;
  String? actionCustom;
  Map<String, String> details; 
  String? notes;
  bool isCustomIngredient;
  bool isCustomAction;
  
  // Multi-Ref
  List<String> appliesToIngredients; // Ingredient IDs
  List<StepOutputRef> appliesToOutputs;
  List<String> appliesToCustom;

  PrepData({
    this.ingredientId,
    this.ingredientCustom,
    this.ingredientNameSnapshot,
    this.action,
    this.actionCustom,
    Map<String, String>? details,
    this.notes,
    this.isCustomIngredient = false,
    this.isCustomAction = false,
    List<String>? appliesToIngredients,
    List<StepOutputRef>? appliesToOutputs,
    List<String>? appliesToCustom,
  }) : details = details ?? {},
       appliesToIngredients = appliesToIngredients ?? [],
       appliesToOutputs = appliesToOutputs ?? [],
       appliesToCustom = appliesToCustom ?? [];

  PrepData copy() => PrepData(
    ingredientId: ingredientId,
    ingredientCustom: ingredientCustom,
    ingredientNameSnapshot: ingredientNameSnapshot,
    action: action,
    actionCustom: actionCustom,
    details: Map.from(details),
    notes: notes,
    isCustomIngredient: isCustomIngredient,
    isCustomAction: isCustomAction,
    appliesToIngredients: List.from(appliesToIngredients),
    appliesToOutputs: AppliesToHelper.copyOutputs(appliesToOutputs),
    appliesToCustom: List.from(appliesToCustom),
  );

  String get summary {
    final act = isCustomAction ? (actionCustom ?? "Prep") : (action ?? "Prep");
    
    // Construct robust summary from multi-refs if available
    final parts = <String>[];
    
    // 1. Ingredients (Count)
    if (appliesToIngredients.isNotEmpty) {
      // Ideally resolve names, but for summary brief:
       parts.add("${appliesToIngredients.length} item${appliesToIngredients.length > 1 ? 's' : ''}");
    }
    // 2. Outputs
    if (appliesToOutputs.isNotEmpty) {
       parts.add("${appliesToOutputs.length} output${appliesToOutputs.length > 1 ? 's' : ''}");
    }
    // 3. Custom
    if (appliesToCustom.isNotEmpty) {
       parts.addAll(appliesToCustom);
    }
    
    // 4. Fallback to Legacy Single
    if (parts.isEmpty && ((isCustomIngredient && ingredientCustom != null) || (!isCustomIngredient && ingredientId != null) || ingredientNameSnapshot != null)) {
         final ing = isCustomIngredient 
          ? (ingredientCustom ?? "item") 
          : (ingredientNameSnapshot ?? "item");
         parts.add(ing);
    }
    
    final target = parts.isNotEmpty ? parts.join(", ") : "item";

    // Smart detail text
    String detailsText = "";
    if (details.containsKey('size')) detailsText += " (${details['size']})";
    if (details.containsKey('endpoint')) detailsText += " ${details['endpoint']}";
    
    return "$act $target$detailsText";
  }
}

// Helper to avoid duplication
class AppliesToHelper {
  static List<StepOutputRef> copyOutputs(List<StepOutputRef> source) {
    return source.map((e) => StepOutputRef(e.stepId, e.output)).toList();
  }
}
