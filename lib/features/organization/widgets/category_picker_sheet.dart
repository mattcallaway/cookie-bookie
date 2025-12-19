import 'package:flutter/material.dart';
import 'package:cookie_bookie/theme/color_tokens.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';
import 'package:cookie_bookie/features/organization/models/vocab_models.dart';
import 'package:cookie_bookie/features/organization/repositories/vocab_repository.dart';
import 'package:provider/provider.dart';

class CategoryPickerSheet extends StatefulWidget {
  final List<CategoryRef> selected;
  final String? groupId;
  final Function(List<CategoryRef>) onSave;

  const CategoryPickerSheet({
    super.key,
    required this.selected,
    this.groupId,
    required this.onSave,
  });

  @override
  State<CategoryPickerSheet> createState() => _CategoryPickerSheetState();
}

class _CategoryPickerSheetState extends State<CategoryPickerSheet> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late VocabRepository _repo;
  
  // Data
  List<Category> _globalCategories = [];
  List<Category> _groupCategories = [];
  bool _isLoading = true;
  
  // Navigation State
  String? _currParentId; // Null = Root
  List<Category> _breadcrumbs = []; 
  
  // Selection State
  late List<CategoryRef> _currentSelection;

  @override
  void initState() {
    super.initState();
    _currentSelection = List.from(widget.selected);
    _tabController = TabController(length: widget.groupId != null ? 2 : 1, vsync: this);
    _repo = context.read<VocabRepository>();
    _loadData();
  }
  
  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    _globalCategories = await _repo.fetchGlobalCategories();
    if (widget.groupId != null) {
      _groupCategories = await _repo.fetchGroupCategories(widget.groupId!);
    }
    
    if (mounted) setState(() => _isLoading = false);
  }
  
  // Computed Tree
  List<Category> get _visibleCategories {
    final pool = _tabController.index == 0 ? _globalCategories : _groupCategories;
    return pool.where((c) => c.parentId == _currParentId).toList();
  }
  
  void _selectCategory(Category c) {
    setState(() {
       final ref = CategoryRef(id: c.id, name: c.name, scope: c.scope);
       if (_currentSelection.contains(ref)) {
         _currentSelection.remove(ref);
       } else {
         _currentSelection.add(ref);
       }
    });
  }
  
  void _drillDown(Category c) {
    setState(() {
      _currParentId = c.id;
      _breadcrumbs.add(c);
    });
  }
  
  void _drillUp(int index) {
    if (index == -1) {
      // Root
      setState(() {
        _currParentId = null;
        _breadcrumbs.clear();
      });
    } else {
      // To specific ancestor
      setState(() {
        _currParentId = _breadcrumbs[index].id;
        _breadcrumbs = _breadcrumbs.sublist(0, index + 1);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: ColorTokens.surfacePrimary,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Handle
          Center(
             child: Container(
               margin: const EdgeInsets.only(top: 12, bottom: 8),
               width: 40, height: 4,
               decoration: BoxDecoration(color: ColorTokens.surfaceSecondary, borderRadius: BorderRadius.circular(2)),
             ),
          ),
          
          // Header & Tabs
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text("Categories", style: TypeTokens.heading),
                const Spacer(),
                TextButton(
                  onPressed: () => widget.onSave(_currentSelection),
                  child: const Text("Done", style: TextStyle(fontWeight: FontWeight.bold)),
                )
              ],
            ),
          ),
          
          if (widget.groupId != null)
            TabBar(
              controller: _tabController,
              labelColor: ColorTokens.brandPrimary,
              unselectedLabelColor: ColorTokens.inkMuted,
              indicatorColor: ColorTokens.brandPrimary,
              onTap: (_) => setState(() => _drillUp(-1)), // Reset nav on tab switch
              tabs: const [
                Tab(text: "Global"),
                Tab(text: "Group"),
              ],
            ),
            
          const Divider(height: 1),
          
          // Breadcrumbs
          if (_breadcrumbs.isNotEmpty)
             Container(
               height: 48,
               alignment: Alignment.centerLeft,
               child: ListView.separated(
                 padding: const EdgeInsets.symmetric(horizontal: 16),
                 scrollDirection: Axis.horizontal,
                 itemCount: _breadcrumbs.length + 1,
                 separatorBuilder: (_, __) => const Icon(Icons.chevron_right, size: 16, color: ColorTokens.inkMuted),
                 itemBuilder: (context, index) {
                    if (index == 0) {
                      return GestureDetector(
                        onTap: () => _drillUp(-1),
                        child: const Center(child: Text("All", style: TextStyle(color: ColorTokens.brandPrimary))),
                      );
                    }
                    final cat = _breadcrumbs[index - 1];
                    final isLast = index == _breadcrumbs.length;
                    return GestureDetector(
                      onTap: isLast ? null : () => _drillUp(index - 1),
                      child: Center(
                        child: Text(
                          cat.name, 
                          style: TextStyle(
                             color: isLast ? ColorTokens.inkPrimary : ColorTokens.brandPrimary,
                             fontWeight: isLast ? FontWeight.bold : FontWeight.normal
                          )
                        ),
                      ),
                    );
                 },
               ),
             ),
             
           // List
           Expanded(
             child: _isLoading 
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: _visibleCategories.length,
                    itemBuilder: (context, index) {
                      final cat = _visibleCategories[index];
                      // Check connectivity
                      final pool = _tabController.index == 0 ? _globalCategories : _groupCategories;
                      final hasChildren = pool.any((c) => c.parentId == cat.id);
                      final isSelected = _currentSelection.any((s) => s.id == cat.id);
                      
                      return ListTile(
                        onTap: () => _selectCategory(cat),
                        leading: Icon(
                          isSelected ? Icons.check_circle : Icons.circle_outlined,
                          color: isSelected ? ColorTokens.brandPrimary : ColorTokens.inkMuted,
                        ),
                        title: Text(cat.name),
                        trailing: hasChildren 
                           ? IconButton(
                               icon: const Icon(Icons.chevron_right),
                               onPressed: () => _drillDown(cat),
                             )
                           : null,
                      );
                    },
                  ),
           ),
        ],
      ),
    );
  }
}
