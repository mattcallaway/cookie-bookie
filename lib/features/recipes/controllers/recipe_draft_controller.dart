import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cookie_bookie/features/recipes/models/recipe_draft.dart';
import 'package:cookie_bookie/features/recipes/models/recipe.dart';
import 'package:cookie_bookie/features/recipes/repositories/recipe_repository.dart';
import 'package:cookie_bookie/features/organization/models/vocab_models.dart';

import 'package:cookie_bookie/features/recipes/constants/cooking_constants.dart';

enum SaveStatus { saved, saving, unsaved }

class RecipeDraftController extends ChangeNotifier {
  RecipeDraft _draft;
  SaveStatus _saveStatus = SaveStatus.saved;
  Timer? _autosaveTimer;
  
  // Undo Stack (Simplified: just last 10 snapshots)
  final List<RecipeDraft> _undoStack = [];
  
  final RecipeRepository? _repository;
  final String? _userId;
  final String? _groupId;
  
  RecipeDraftController({RecipeDraft? draft, RecipeRepository? repository, String? userId, String? groupId}) 
      : _draft = draft ?? RecipeDraft(),
        _repository = repository,
        _userId = userId,
        _groupId = groupId;

  RecipeDraft get draft => _draft;
  SaveStatus get saveStatus => _saveStatus;
  bool get canUndo => _undoStack.isNotEmpty;

  void _pushUndoState() {
    // Deep copy current state before mutation
    // In a real app, strict immutability or more efficient diffing would be better
    // For this prototype, copying the object graph is "okay" given small size.
    if (_undoStack.length >= 10) _undoStack.removeAt(0);
    _undoStack.add(_draft.copyWith());
    notifyListeners();
  }

  void undo() {
    if (_undoStack.isEmpty) return;
    _draft = _undoStack.removeLast();
    _saveStatus = SaveStatus.unsaved;
    _triggerAutosave();
    notifyListeners();
  }

  void updateTitle(String newTitle) {
    if (_draft.title == newTitle) return;
    _mutate(() => _draft.title = newTitle);
  }

  Timer? _autoAppendTimer;

  // --- Ingredient Actions ---
  
  void updateIngredient(int index, String text) {
    if (index < 0 || index >= _draft.ingredients.length) return;
    _draft.ingredients[index].text = text;
    _markDirty();
    
    // Auto-append if last row modified & non-empty
    if (index == _draft.ingredients.length - 1 && text.trim().isNotEmpty) {
      _scheduleAutoAppend(isIngredient: true);
    }
  }
  
  void addIngredient({String text = ''}) {
    _mutate(() {
      _draft.ingredients.add(IngredientDraft(text: text));
    });
  }

  void pasteIngredients(String clipboardText) {
    _mutate(() {
      final lines = clipboardText.split('\n').where((l) => l.trim().isNotEmpty);
      for (final line in lines) {
         _draft.ingredients.add(IngredientDraft(text: line.trim()));
      }
      // Ensure specific empty row at end? Optional.
    });
  }
  
  void removeIngredient(int index) {
    _mutate(() {
      _draft.ingredients.removeAt(index);
      // Ensure at least one? Or 2? User requested 2 initially.
      // If dropping below 1, maybe add one back?
      if (_draft.ingredients.isEmpty) {
        _draft.ingredients.add(IngredientDraft());
      }
    });
  }
  
  void reorderIngredients(int oldIndex, int newIndex) {
    _mutate(() {
      if (oldIndex < newIndex) {
        newIndex -= 1;
      }
      final item = _draft.ingredients.removeAt(oldIndex);
      _draft.ingredients.insert(newIndex, item);
    });
  }

  // --- Step Actions ---

  void updateStep(int index, String text) {
    if (index < 0 || index >= _draft.steps.length) return;
    _draft.steps[index].text = text;
    _markDirty();
    
    if (index == _draft.steps.length - 1 && text.trim().isNotEmpty) {
      _scheduleAutoAppend(isIngredient: false);
    }
  }
  
  void addStep({String text = ''}) {
    _mutate(() {
      _draft.steps.add(StepDraft(text: text));
    });
  }

  void removeStep(int index) {
    _mutate(() {
      _draft.steps.removeAt(index);
      if (_draft.steps.isEmpty) {
        _draft.steps.add(StepDraft());
      }
    });
  }

  void reorderSteps(int oldIndex, int newIndex) {
    _mutate(() {
      if (oldIndex < newIndex) {
        newIndex -= 1;
      }
      final item = _draft.steps.removeAt(oldIndex);
      _draft.steps.insert(newIndex, item);
    });
  }
  
  // Helpers
  void updateStepHeat(int stepIndex, HeatData heat) {
    if (stepIndex < 0 || stepIndex >= _draft.steps.length) return;
    _mutate(() {
      _draft.steps[stepIndex].heat = heat;
      _updateAutoOutputs(stepIndex);
    });
  }

  void updateStepTime(int stepIndex, TimeData time) {
    if (stepIndex < 0 || stepIndex >= _draft.steps.length) return;
    _mutate(() {
      _draft.steps[stepIndex].timer = time;
    });
  }
  
  void updateStepPrep(int stepIndex, PrepData prep) {
     if (stepIndex < 0 || stepIndex >= _draft.steps.length) return;
     
     // Populate snapshot for display
     if (!prep.isCustomIngredient && prep.ingredientId != null) {
       final ing = _draft.ingredients.firstWhere((i) => i.id == prep.ingredientId, orElse: () => IngredientDraft(text: ''));
       if (ing.text.isNotEmpty) {
         prep.ingredientNameSnapshot = ing.text;
       }
     }
     
     _mutate(() {
       _draft.steps[stepIndex].prep = prep;
       // Also clear legacy simple string if using rich data
       _draft.steps[stepIndex].prepAction = null;
     });
  }

  void updateStepOutputs(int stepIndex, List<String> outputs) {
    if (stepIndex < 0 || stepIndex >= _draft.steps.length) return;
    _mutate(() {
      _draft.steps[stepIndex].outputs = outputs;
    });
  }

  void _updateAutoOutputs(int stepIndex) {
    // Generates outputs like "Chopped Onion" or "Boiled Beef"
    final step = _draft.steps[stepIndex];
    final outputs = <String>[];
    
    // 1. Check Prep
    if (step.prep != null) {
      final verb = step.prep!.action;
      if (verb != null && CookingConstants.verbToPastTense.containsKey(verb)) {
         final pastTense = CookingConstants.verbToPastTense[verb]!;
         final targets = _resolveTargetNames(step.prep!.appliesToIngredients, step.prep!.appliesToOutputs, step.prep!.appliesToCustom);
         
         if (targets.isNotEmpty) {
           for (final t in targets) {
             outputs.add("$pastTense $t");
           }
         }
      }
    }
    
    // 2. Check Heat
    if (step.heat != null) {
      final verb = step.heat!.method;
      if (verb != null && CookingConstants.verbToPastTense.containsKey(verb)) {
         final pastTense = CookingConstants.verbToPastTense[verb]!;
         final targets = _resolveTargetNames(step.heat!.appliesToIngredients, step.heat!.appliesToOutputs, step.heat!.appliesToCustom);
         
         for (final t in targets) {
             outputs.add("$pastTense $t");
         }
      }
    }
    
    // Update step outputs (Unique)
    if (outputs.isNotEmpty) {
       step.outputs = outputs.toSet().toList();
    }
  }
  
  List<String> _resolveTargetNames(List<String> ingIds, List<StepOutputRef> outRefs, List<String> custom) {
    final names = <String>[];
    for (final id in ingIds) {
      final ing = _draft.ingredients.firstWhere((i) => i.id == id, orElse: () => IngredientDraft(text: ''));
      if (ing.text.isNotEmpty) names.add(ing.text);
    }
    names.addAll(outRefs.map((o) => o.output));
    names.addAll(custom);
    return names;
  }

  void _scheduleAutoAppend({required bool isIngredient}) {
    _autoAppendTimer?.cancel();
    _autoAppendTimer = Timer(const Duration(milliseconds: 600), () {
       if (isIngredient) {
         // Verify last is still non-empty
         if (_draft.ingredients.isNotEmpty && _draft.ingredients.last.text.trim().isNotEmpty) {
           addIngredient();
         }
       } else {
         if (_draft.steps.isNotEmpty && _draft.steps.last.text.trim().isNotEmpty) {
           addStep();
         }
       }
    });
  }


  // --- Settings Actions ---
  
  void updateServings(int value) {
     if (value < 1) return;
     _mutate(() {
       _draft.servings = value;
     });
  }
  
  void updateSensitivity(String value) {
    _mutate(() {
      _draft.sensitivity = value;
    });
  }
  
  void updateNotes(String value) {
    _mutate(() {
      _draft.notes = value;
    });
  }


  
  void updateCategories(List<CategoryRef> categories) {
    _mutate(() => _draft.categories = categories);
  }
  
  void updateTags(List<TagRef> tags) {
    _mutate(() => _draft.tags = tags);
  }

  void _mutate(VoidCallback action) {
    _pushUndoState();
    action();
    _markDirty();
  }

  void _markDirty() {
    _saveStatus = SaveStatus.saving;
    notifyListeners();
    _triggerAutosave();
  }



  bool get hasUnsavedChanges => _saveStatus != SaveStatus.saved;

  String? validate() {
    if (_draft.title.trim().isEmpty) return "Please enter a recipe title";
    if (_draft.ingredients.where((i) => i.text.isNotEmpty).isEmpty) return "Add at least one ingredient";
    if (_draft.steps.where((s) => s.text.isNotEmpty).isEmpty) return "Add at least one step";
    return null;
  }

  Future<bool> saveDraft() async {
    // Drafts just need a title (or implicit ID, but title is good UX)
    if (_draft.title.trim().isEmpty) _draft.title = "Untitled Draft";
    
    _mutate(() => _draft.isDraft = true);
    // Don't validate fully for drafts
    
    _saveStatus = SaveStatus.saving;
    notifyListeners();
    
    await _saveToFirestore();
    
    if (_saveStatus == SaveStatus.unsaved) return false;
    
    _saveStatus = SaveStatus.saved;
    notifyListeners();
    return true;
  }

  Future<bool> publish() async {
    final error = validate();
    if (error != null) {
      // Caller handles showing error
      return false; 
    }
    
    _mutate(() => _draft.isDraft = false);
    
    _saveStatus = SaveStatus.saving;
    notifyListeners();
    
    await _saveToFirestore();
    
    if (_saveStatus == SaveStatus.unsaved) return false;
    
    _saveStatus = SaveStatus.saved;
    notifyListeners();
    return true;
  }

  Future<void> _saveToFirestore() async {
    if (_repository == null || _userId == null) return;

    // Parse simple ints
    int prep = 0;
    try { prep = int.parse(_draft.prepTime?.replaceAll(RegExp(r'[^0-9]'), '') ?? '0'); } catch (_) {}
    int cook = 0;
    try { cook = int.parse(_draft.cookTime?.replaceAll(RegExp(r'[^0-9]'), '') ?? '0'); } catch (_) {}
    int yieldAmt = _draft.servings;
    
    // Map Ingredients
    final ingredientsMap = _draft.ingredients
        .where((i) => i.text.isNotEmpty)
        .map((i) => {
          'id': i.id,
          'text': i.text,
          'amount': i.amount,
          'prepNote': i.prepNote,
          'isHeader': i.isHeader,
        }).toList();

    // Map Steps
    final stepsMap = _draft.steps
        .where((s) => s.text.isNotEmpty)
        .map((s) => {
          'id': s.id,
          'text': s.text,
          
          // Rich Data
          'heat': s.heat == null ? null : {
             'temperature': s.heat!.temperature,
             'unit': s.heat!.unit,
             'method': s.heat!.method,
             'category': s.heat!.category,
             'isCustom': s.heat!.isCustom,
             'intensity': s.heat!.intensity,
             'appliesToIngredients': s.heat!.appliesToIngredients,
             'appliesToOutputs': s.heat!.appliesToOutputs.map((e) => e.toMap()).toList(),
             'appliesToCustom': s.heat!.appliesToCustom,
          },
          'timer': s.timer == null ? null : {
             'durationSeconds': s.timer!.durationSeconds,
             'condition': s.timer!.condition,
             'note': s.timer!.note,
             'isCondition': s.timer!.isCondition,
          },
          'prep': s.prep == null ? null : {
             'ingredientId': s.prep!.ingredientId,
             'ingredientCustom': s.prep!.ingredientCustom,
             'action': s.prep!.action,
             'actionCustom': s.prep!.actionCustom,
             'details': s.prep!.details,
             'notes': s.prep!.notes,
             'isCustomIngredient': s.prep!.isCustomIngredient,
             'isCustomAction': s.prep!.isCustomAction,
             // Persist snapshot in case ingredient is deleted later
             'ingredientNameSnapshot': s.prep!.ingredientNameSnapshot, 
             
             // Multi-Ref
             'appliesToIngredients': s.prep!.appliesToIngredients,
             'appliesToOutputs': s.prep!.appliesToOutputs.map((e) => e.toMap()).toList(),
             'appliesToCustom': s.prep!.appliesToCustom,
          },
          'outputs': s.outputs,
          
          // Legacy Fallbacks
          'timerDuration': s.timerDuration,
          'heatLevel': s.heatLevel,
          'prepAction': s.prepAction,
        }).toList();

    // Construct Recipe Object
    // Note: We need to import Recipe model to do this properly or use dynamic map if imports are restricted in this tool usage context.
    // Assuming imports are valid.
    
    try {
       final recipe = Recipe(
         id: _draft.id,
         ownerId: _userId!,
         title: _draft.title,
         description: _draft.notes,
         yieldAmount: yieldAmt,
         yieldUnit: 'servings',
         prepTimeMinutes: prep,
         cookTimeMinutes: cook,
         ovenTemp: 350, // Default
         ovenUnit: 'F',
         ingredients: ingredientsMap,
         steps: stepsMap,
         categories: _draft.categories.map((c) => c.toMap()).toList(),
         tags: _draft.tags.map((t) => t.toMap()).toList(),
         createdAt: DateTime.now(), 
         updatedAt: DateTime.now(),
         isDraft: _draft.isDraft,
       );
       
       await _repository!.createRecipe(recipe);
       
    } catch (e) {
       debugPrint("Save failed: $e");
       _saveStatus = SaveStatus.unsaved;
       notifyListeners();
    }
  }

  void _triggerAutosave() {
    _autosaveTimer?.cancel();
    _autosaveTimer = Timer(const Duration(milliseconds: 1500), () { // Increased debounce for network
      _savedToCloud();
    });
  }

  bool _isDisposed = false;

  @override
  void dispose() {
    _autosaveTimer?.cancel();
    _isDisposed = true;
    super.dispose();
  }

  Future<void> _savedToCloud() async {
      if (_isDisposed) return;
      _saveStatus = SaveStatus.saving;
      notifyListeners();
      
      await _saveToFirestore();
      
      if (_isDisposed) return;
      _saveStatus = SaveStatus.saved;
      notifyListeners();
  }
}
