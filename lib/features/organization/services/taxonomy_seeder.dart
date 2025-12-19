import 'package:cookie_bookie/features/organization/models/vocab_models.dart';
import 'package:cookie_bookie/features/organization/repositories/vocab_repository.dart';

class TaxonomySeeder {
  final VocabRepository _repo;
  final String _systemUserId = "system";

  TaxonomySeeder(this._repo);

  Future<void> seedIfEmpty() async {
    final existing = await _repo.fetchGlobalCategories();
    if (existing.isNotEmpty) return; // Already seeded
    
    // Seed Categories
    await _seedCategories();
    
    // Seed Tags
    await _seedTags();
  }

  Future<void> _seedCategories() async {
    final List<Category> cats = [];
    
    // Helper
    void add(String name, {String? parentId, List<String>? parentNames, List<String>? parentIds}) {
      final pIds = parentIds ?? [];
      final pNames = parentNames ?? [];
      
      final c = Category.create(
        name: name,
        scope: VocabularyScope.global,
        createdBy: _systemUserId,
        locked: true,
        parentId: parentId,
        ancestorIds: pIds,
        ancestorNames: pNames,
      );
      cats.add(c);
    }
    
    // Root: Meals
    final meals = Category.create(name: "Meals", scope: VocabularyScope.global, createdBy: _systemUserId, locked: true);
    cats.add(meals);
    
    // Meals children
    for (var m in ["Breakfast", "Brunch", "Lunch", "Dinner", "Late Night"]) {
      add(m, parentId: meals.id, parentNames: ["Meals"], parentIds: [meals.id]);
    }
    
    // Snacks (nested under Meals or separate? Spec implies separate top-levels or sub-roots.. let's make Roots for major sections)
    // 7.1 Course & Meal Type (Grouped logic: Let's make "Course" a root for pure correctness, or follow spec list as Roots)
    // Spec lists: Meals, Snacks, Soups & Stews, Salads & Bowls, Sides, Desserts, Breads & Baking, Drinks.
    
    // Helper for trees
    Future<void> processTree(String rootName, Map<String, List<String>> tree) async {
       final root = Category.create(name: rootName, scope: VocabularyScope.global, createdBy: _systemUserId, locked: true);
       cats.add(root);
       
       for (final entry in tree.entries) {
          final subName = entry.key;
          final leaves = entry.value;
          
          if (leaves.isEmpty) {
             // Direct child
             add(subName, parentId: root.id, parentNames: [rootName], parentIds: [root.id]);
          } else {
             // Intermediate
             final sub = Category.create(
               name: subName, 
               scope: VocabularyScope.global, 
               parentId: root.id, 
               ancestorIds: [root.id], 
               ancestorNames: [rootName],
               createdBy: _systemUserId, 
               locked: true
             );
             cats.add(sub);
             
             for (final leaf in leaves) {
               add(leaf, parentId: sub.id, parentNames: [rootName, subName], parentIds: [root.id, sub.id]);
             }
          }
       }
    }
    
    // 7.1 Structure
    /*
      Meals -> [Breakfast, ...]
      Snacks -> {Savory Snacks:[], Sweet Snacks:[], Appetizers...: [Dips..., Finger...]} 
      Actually, let's flatten slightly for readability in code but maintain hierarchy.
    */
    
    // 1. Snacks
    final snackRoot = Category.create(name: "Snacks & Appz", scope: VocabularyScope.global, createdBy: _systemUserId, locked: true);
    cats.add(snackRoot);
    add("Savory Snacks", parentId: snackRoot.id, parentIds: [snackRoot.id], parentNames: [snackRoot.name]);
    add("Sweet Snacks", parentId: snackRoot.id, parentIds: [snackRoot.id], parentNames: [snackRoot.name]);
    final appz = Category.create(name: "Appetizers", scope: VocabularyScope.global, parentId: snackRoot.id, ancestorIds: [snackRoot.id], ancestorNames: [snackRoot.name], createdBy: _systemUserId, locked: true);
    cats.add(appz);
    add("Dips & Spreads", parentId: appz.id, parentIds: [snackRoot.id, appz.id], parentNames: [snackRoot.name, appz.name]);
    add("Finger Foods", parentId: appz.id, parentIds: [snackRoot.id, appz.id], parentNames: [snackRoot.name, appz.name]);
    
    // 2. Soups
    final soups = Category.create(name: "Soups & Stews", scope: VocabularyScope.global, createdBy: _systemUserId, locked: true);
    cats.add(soups);
    for (var s in ["Brothy Soups", "Creamy Soups", "Chili", "Stews"]) {
       add(s, parentId: soups.id, parentIds: [soups.id], parentNames: [soups.name]);
    }
    
    // 3. Salads
    final salads = Category.create(name: "Salads & Bowls", scope: VocabularyScope.global, createdBy: _systemUserId, locked: true);
    cats.add(salads);
    for (var s in ["Green Salads", "Grain Bowls", "Pasta Salads"]) {
       add(s, parentId: salads.id, parentIds: [salads.id], parentNames: [salads.name]);
    }
    
    // 4. Proteins (Root)
    final protein = Category.create(name: "Proteins", scope: VocabularyScope.global, createdBy: _systemUserId, locked: true);
    cats.add(protein);
    
    // Chicken
    final chicken = Category.create(name: "Chicken", scope: VocabularyScope.global, parentId: protein.id, ancestorIds: [protein.id], ancestorNames: [protein.name], createdBy: _systemUserId, locked: true);
    cats.add(chicken);
    add("Roasted Chicken", parentId: chicken.id, parentIds: [protein.id, chicken.id], parentNames: [protein.name, chicken.name]);
    add("Fried Chicken", parentId: chicken.id, parentIds: [protein.id, chicken.id], parentNames: [protein.name, chicken.name]);
    
    // Beef
    final beef = Category.create(name: "Beef", scope: VocabularyScope.global, parentId: protein.id, ancestorIds: [protein.id], ancestorNames: [protein.name], createdBy: _systemUserId, locked: true);
    cats.add(beef);
    add("Steak", parentId: beef.id, parentIds: [protein.id, beef.id], parentNames: [protein.name, beef.name]);
    add("Ground Beef", parentId: beef.id, parentIds: [protein.id, beef.id], parentNames: [protein.name, beef.name]);
    
    // Seafood, Pork, Lamb... (Simplified for brevity but can expand)
    add("Seafood", parentId: protein.id, parentIds: [protein.id], parentNames: [protein.name]);
    add("Pork", parentId: protein.id, parentIds: [protein.id], parentNames: [protein.name]);
    add("Plant Proteins", parentId: protein.id, parentIds: [protein.id], parentNames: [protein.name]);
    
    // 5. Cuisine
    final cuisine = Category.create(name: "Cuisine", scope: VocabularyScope.global, createdBy: _systemUserId, locked: true);
    cats.add(cuisine);
    for (var c in ["American", "Italian", "Mexican", "Asian", "Indian", "Mediterranean", "French"]) {
      add(c, parentId: cuisine.id, parentIds: [cuisine.id], parentNames: [cuisine.name]);
    }
    
    await _repo.batchCreateGlobalCategories(cats);
  }
  
  Future<void> _seedTags() async {
    final tags = [
      "quick", "weeknight", "meal-prep", "freezer-friendly", "make-ahead",
      "one-pot", "sheet-pan", "slow-cooker", "pressure-cooker", "air-fryer",
      "kid-friendly", "crowd-pleaser", "budget", "comfort-food",
      "spicy", "mild", "smoky", "tangy", "creamy", "crunchy",
      "vegan", "vegetarian", "gluten-free", "dairy-free", "nut-free", "low-carb", "high-protein",
      "breakfast", "lunch", "dinner", "snack", "dessert",
      "holiday", "summer", "fall", "winter", "spring"
    ];
    
    final tagObjs = tags.map((n) => Tag.create(
      name: n, 
      ownerId: _systemUserId, // Owned by system
      source: TagSource.system,
      visibility: TagVisibility.public,
    )).toList();
    
    await _repo.batchCreateSystemTags(tagObjs);
  }
}
