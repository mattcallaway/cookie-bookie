import 'package:flutter/material.dart';
import 'package:cookie_bookie/theme/color_tokens.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';
import 'package:cookie_bookie/features/recipes/models/recipe_draft.dart';
import 'package:cookie_bookie/features/recipes/constants/cooking_constants.dart';
import 'package:cookie_bookie/shared/widgets/primary_button.dart';
import 'package:cookie_bookie/features/recipes/services/prep_favorites_service.dart';
import 'package:cookie_bookie/features/recipes/widgets/pickers/reference_picker_sheet.dart';

class PrepPickerSheet extends StatefulWidget {
  final PrepData? initialData;
  final List<IngredientDraft> ingredients; // For context
  final List<StepDraft> steps;
  final int stepIndex;
  final Function(PrepData) onSave;

  const PrepPickerSheet({
    super.key, 
    this.initialData, 
    required this.ingredients, 
    required this.steps,
    required this.stepIndex,
    required this.onSave
  });

  @override
  State<PrepPickerSheet> createState() => _PrepPickerSheetState();
}

class _PrepPickerSheetState extends State<PrepPickerSheet> with SingleTickerProviderStateMixin {
  late PrepData _currentData;
  late TabController _categoryTabController;
  
  // Local state for UI
  List<String> _favorites = [];
  String _activeCategory = "Cut & Shape";
  
  @override
  void initState() {
    super.initState();
    _currentData = widget.initialData?.copy() ?? PrepData();
    _categoryTabController = TabController(length: CookingConstants.prepActionCategories.length, vsync: this);
    _categoryTabController.addListener(() {
      if (_categoryTabController.indexIsChanging) return;
      setState(() {
        _activeCategory = CookingConstants.prepActionCategories.keys.elementAt(_categoryTabController.index);
      });
    });
    
    // Load favorites
    _loadFavorites();
  }
  
  Future<void> _loadFavorites() async {
    final favs = await PrepFavoritesService.getFavorites();
    if (mounted) setState(() => _favorites = favs);
  }
  
  Future<void> _toggleFavorite(String action) async {
    await PrepFavoritesService.toggleFavorite(action);
    _loadFavorites(); // Reload to update UI sorting
  }

  @override
  void dispose() {
    _categoryTabController.dispose();
    super.dispose();
  }
  
  // --- Helpers ---
  
  void _showReferencePicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ReferencePickerSheet(
        ingredients: widget.ingredients,
        steps: widget.steps,
        currentStepIndex: widget.stepIndex,
        initialIngredients: _currentData.appliesToIngredients,
        initialOutputs: _currentData.appliesToOutputs,
        initialCustom: _currentData.appliesToCustom,
        onSave: (ings, outs, custom) {
          setState(() {
            _currentData.appliesToIngredients = ings;
            _currentData.appliesToOutputs = outs;
            _currentData.appliesToCustom = custom;
            
            // Sync legacy fields for backward compat or simple display if single item
            if (ings.isNotEmpty) {
               _currentData.ingredientId = ings.first;
            } else {
               _currentData.ingredientId = null;
            }
          });
          Navigator.pop(context);
        },
      ),
    );
  }

  /* 
  Legacy helper: effectively replaced by list ops below
  void _updateIngredient(String? id, String? custom, String? nameSnapshot) { ... }
  */
  
  void _toggleIngredient(String id) {
     setState(() {
       if (_currentData.appliesToIngredients.contains(id)) {
         _currentData.appliesToIngredients.remove(id);
       } else {
         _currentData.appliesToIngredients.add(id);
       }
       
       // Legacy sync
       if (_currentData.appliesToIngredients.isNotEmpty) {
          _currentData.ingredientId = _currentData.appliesToIngredients.last;
       } else {
          _currentData.ingredientId = null;
       }
     });
  }

  void _updateAction(String? action, String? custom) {
    setState(() {
      _currentData.action = action;
      _currentData.actionCustom = custom;
      _currentData.isCustomAction = custom != null;
    });
  }
  
  void _updateDetail(String key, String? value) {
    setState(() {
      if (value == null) {
        _currentData.details.remove(key);
      } else {
        _currentData.details[key] = value;
      }
    });
  }
  
  String _getAppliesToSummary() {
    final count = _currentData.appliesToIngredients.length + _currentData.appliesToOutputs.length + _currentData.appliesToCustom.length;
    if (count == 0) return "Nothing specific";
    return "$count items";
  }

  @override
  Widget build(BuildContext context) {
    // Generate summary for preview (uses updated PrepData logic)
    final summary = _currentData.summary;

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: ColorTokens.surfacePrimary,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Handle
          Center(
             child: Container(
               margin: const EdgeInsets.only(top: 12, bottom: 8),
               width: 40, height: 4,
               decoration: BoxDecoration(color: ColorTokens.surfaceSecondary, borderRadius: BorderRadius.circular(2)),
             ),
          ),
          
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Live Preview
                 Text(
                  summary.isEmpty || summary == "Prep item" ? "Set Prep..." : summary,
                  style: TypeTokens.heading.copyWith(fontSize: 18, color: ColorTokens.brandPrimary),
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                
                // Applies To Chips
                 Text("Applies to", style: TypeTokens.label.copyWith(color: ColorTokens.inkMuted)),
                 const SizedBox(height: 8),
                 Wrap(
                   spacing: 8,
                   runSpacing: 8,
                   crossAxisAlignment: WrapCrossAlignment.center,
                   children: [
                      // Ingredients
                      ..._currentData.appliesToIngredients.map((id) {
                         final ing = widget.ingredients.firstWhere((i) => i.id == id, orElse: () => IngredientDraft(text: '?'));
                         return Chip(
                           label: Text(ing.text),
                           backgroundColor: ColorTokens.surfaceSecondary,
                           onDeleted: () => setState(() => _currentData.appliesToIngredients.remove(id)),
                         );
                      }),
                      // Outputs
                      ..._currentData.appliesToOutputs.map((out) {
                         return Chip(
                           label: Text(out.output),
                           backgroundColor: ColorTokens.surfaceSecondary,
                           onDeleted: () => setState(() => _currentData.appliesToOutputs.remove(out)),
                         );
                      }),
                      // Custom
                      ..._currentData.appliesToCustom.map((txt) {
                         return Chip(
                           label: Text(txt),
                           backgroundColor: ColorTokens.surfaceSecondary,
                           onDeleted: () => setState(() => _currentData.appliesToCustom.remove(txt)),
                         );
                      }),
                      // Add Button
                      ActionChip(
                        avatar: const Icon(Icons.add, size: 16, color: ColorTokens.brandPrimary),
                        label: const Text("Add items"),
                        backgroundColor: Colors.transparent,
                        side: const BorderSide(color: ColorTokens.strokeLight),
                        onPressed: _showReferencePicker,
                      )
                   ],
                 ),
              ],
            ),
          ),
          
          const Divider(),
          
          // Main Scrollable Area
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  
                  // 2. Actions
                  _buildSectionHeader("Action"),
                  _buildActionSelector(),
                  
                  const SizedBox(height: 16),
                  
                  // 3. Details (Contextual)
                  if (_currentData.action != null && !_currentData.isCustomAction)
                    _buildContextualDetails(),
                    
                ],
              ),
            ),
          ),
          
          // Footer
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: PrimaryButton(
              label: "Save Prep",
              onPressed: () {
                // Allow save if action set or refs set
                widget.onSave(_currentData);
              },
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(title, style: TypeTokens.label),
    );
  }
  
  Widget _buildIngredientSelector() {
    final validIngredients = widget.ingredients.where((i) => i.text.isNotEmpty).toList();
    
    return SizedBox(
      height: 40,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: validIngredients.length + 1, // +1 for Custom
        separatorBuilder: (_,__) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          if (index == validIngredients.length) {
            // Custom Chip
            final isSelected = _currentData.isCustomIngredient;
            return ActionChip(
              label: const Text("Custom..."),
              backgroundColor: isSelected ? ColorTokens.brandPrimary : ColorTokens.surfaceElevated,
              labelStyle: TextStyle(color: isSelected ? Colors.white : ColorTokens.inkPrimary),
              onPressed: () {
                  // Show dialog for custom
                  showDialog(context: context, builder: (c) => _buildCustomDialog("Custom Ingredient", (val) {
                     setState(() {
                         _currentData.appliesToCustom.add(val);
                         _currentData.isCustomIngredient = true;
                         _currentData.ingredientCustom = val; // Legacy
                     });
                  }, c));
              },
            );
          }
           
          final ing = validIngredients[index];
          final isSelected = _currentData.appliesToIngredients.contains(ing.id);
          return FilterChip(
            label: Text(ing.text),
            selected: isSelected,
            showCheckmark: false,
            backgroundColor: ColorTokens.surfaceElevated,
            selectedColor: ColorTokens.brandPrimary,
            labelStyle: TextStyle(color: isSelected ? Colors.white : ColorTokens.inkPrimary),
            onSelected: (val) {
               _toggleIngredient(ing.id);
            },
          );
        },
      ),
    );
  }
  
  Widget _buildActionSelector() {
    final categories = CookingConstants.prepActionCategories.keys.toList();
    
    return Column(
      children: [
        // Tabs
        TabBar(
          controller: _categoryTabController,
          isScrollable: true,
          labelColor: ColorTokens.inkPrimary,
          unselectedLabelColor: ColorTokens.inkMuted,
          indicatorColor: ColorTokens.brandPrimary,
          tabs: categories.map((c) => Tab(text: c)).toList(),
          onTap: (index) {
             // Tab controller listener handles state update
          },
        ),
        
        const SizedBox(height: 12),
        
        // Action Chips Grid
        Container(
           height: 200, // Fixed height for area
           padding: const EdgeInsets.symmetric(horizontal: 16),
           child: Builder(
             builder: (context) {
               final actions = CookingConstants.prepActionCategories[_activeCategory] ?? [];
               // Sort: Favorites first, then A-Z (already A-Z in constants)
               final sortedActions = List<String>.from(actions);
               sortedActions.sort((a, b) {
                 final favA = _favorites.contains(a) ? 0 : 1;
                 final favB = _favorites.contains(b) ? 0 : 1;
                 if (favA != favB) return favA.compareTo(favB);
                 return a.compareTo(b); // Fallback to alpha
               });
               
               return GridView.builder(
                 gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                   crossAxisCount: 2,
                   childAspectRatio: 3.5,
                   crossAxisSpacing: 8,
                   mainAxisSpacing: 8,
                 ),
                 itemCount: sortedActions.length,
                 itemBuilder: (context, index) {
                   final action = sortedActions[index];
                   final isFav = _favorites.contains(action);
                   final isSelected = _currentData.action == action;
                   
                   return GestureDetector(
                     onTap: () => _updateAction(action, null),
                     child: Container(
                       decoration: BoxDecoration(
                         color: isSelected ? ColorTokens.brandPrimary : ColorTokens.surfaceElevated,
                         borderRadius: BorderRadius.circular(8),
                         border: Border.all(color: ColorTokens.surfaceSecondary),
                       ),
                       padding: const EdgeInsets.symmetric(horizontal: 12),
                       child: Row(
                         children: [
                           Expanded(
                             child: Text(
                               action, 
                               style: TextStyle(
                                 fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                 color: isSelected ? Colors.white : ColorTokens.inkPrimary
                               ),
                               overflow: TextOverflow.ellipsis
                             )
                           ),
                           GestureDetector(
                             onTap: () => _toggleFavorite(action),
                             child: Icon(
                               isFav ? Icons.star : Icons.star_border,
                               size: 18,
                               color: isFav ? (isSelected ? Colors.white : Colors.amber) : ColorTokens.inkMuted,
                             ),
                           )
                         ],
                       ),
                     ),
                   );
                 },
               );
             }
           ),
        ),
      ],
    );
  }
  
  Widget _buildContextualDetails() {
    // Logic to show Size, Endpoint etc based on action category
    // We infer category from the action if needed, or use active tab.
    // Using simple mapping:
    // Cut -> Size
    // Wash -> Endpoint
    // Mix -> Endpoint
    // Season -> Coverage
    
    final cat = _activeCategory;
    
    if (cat.contains("Cut") || cat.contains("Shape")) {
       return _buildDetailSection("Size", "size", CookingConstants.prepDetails["sizes"]!);
    }
    if (cat.contains("Wash")) {
       return _buildDetailSection("Done when...", "endpoint", CookingConstants.prepDetails["washEndpoints"]!);
    }
    if (cat.contains("Mix")) {
       return _buildDetailSection("Consistency", "endpoint", CookingConstants.prepDetails["mixEndpoints"]!);
    }
     if (cat.contains("Season")) {
       return _buildDetailSection("Coverage", "coverage", CookingConstants.prepDetails["coverage"]!);
    }
    
    return const SizedBox.shrink(); 
  }
  
  Widget _buildDetailSection(String label, String key, List<String> options) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(label),
        SizedBox(
          height: 120,
          child: ListView(
             scrollDirection: Axis.horizontal,
             padding: const EdgeInsets.symmetric(horizontal: 16),
             children: options.map((opt) {
                final isSelected = _currentData.details[key] == opt;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(opt),
                    selected: isSelected,
                    onSelected: (val) => _updateDetail(key, val ? opt : null),
                  ),
                );
             }).toList(),
          ),
        )
      ],
    );
  }

  Widget _buildCustomDialog(String title, Function(String) onCommit, BuildContext dialogContext) {
    String val = "";
    return AlertDialog(
      title: Text(title),
      content: TextField(
        autofocus: true,
        onChanged: (v) => val = v,
        decoration: const InputDecoration(hintText: "Type here..."),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text("Cancel")),
        TextButton(onPressed: () {
          if (val.isNotEmpty) onCommit(val);
          Navigator.pop(dialogContext);
        }, child: const Text("Done")),
      ],
    );
  }
}
