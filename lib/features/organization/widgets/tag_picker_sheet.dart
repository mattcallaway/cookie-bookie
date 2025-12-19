import 'package:flutter/material.dart';
import 'package:cookie_bookie/theme/color_tokens.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';
import 'package:cookie_bookie/features/organization/models/vocab_models.dart';
import 'package:cookie_bookie/features/organization/repositories/vocab_repository.dart';
import 'package:cookie_bookie/features/organization/services/tag_service.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TagPickerSheet extends StatefulWidget {
  final List<TagRef> selected;
  final String? groupId;
  final Function(List<TagRef>) onSave;

  const TagPickerSheet({
    super.key,
    required this.selected,
    this.groupId,
    required this.onSave,
  });

  @override
  State<TagPickerSheet> createState() => _TagPickerSheetState();
}

class _TagPickerSheetState extends State<TagPickerSheet> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late VocabRepository _repo;
  late TagService _tagService;
  late String _userId;
  
  // Data
  List<Tag> _myTags = [];
  List<TagIndexEntry> _groupSuggestions = [];
  List<Tag> _systemTags = []; // Fetched as "Global" suggestions in tab
  
  bool _isLoading = true;
  String _searchQuery = "";
  
  // Selection
  late List<TagRef> _currentSelection;

  @override
  void initState() {
    super.initState();
    _currentSelection = List.from(widget.selected);
    _tabController = TabController(length: 2, vsync: this);
    _repo = context.read<VocabRepository>();
    _tagService = TagService(_repo);
    _userId = FirebaseAuth.instance.currentUser?.uid ?? '';
    
    _loadData();
  }
  
  Future<void> _loadData() async {
    if (_userId.isEmpty) return;
    setState(() => _isLoading = true);
    
    _myTags = await _repo.fetchUserTags(_userId);
    
    // Fetch Suggestions (Group or System)
    // For now, let's just fetch System tags (as "Global") ideas 
    // And if groupId, fetch group index too.
    
    final systemTagsRef = await _repo.fetchUserTags("system"); // Assuming system user
    _systemTags = systemTagsRef;
    
    if (widget.groupId != null) {
      _groupSuggestions = await _repo.fetchGroupTagIndex(widget.groupId!);
    }
    
    if (mounted) setState(() => _isLoading = false);
  }
  
  List<Tag> get _filteredMyTags {
    if (_searchQuery.isEmpty) return _myTags;
    return _myTags.where((t) => t.name.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
  }
  
  List<dynamic> get _filteredSuggestions {
    // Mashup of System Tags and Group Index
    // In a real app, logic would be fancier
    if (widget.groupId != null) {
      // Prioritize group
       if (_searchQuery.isEmpty) return _groupSuggestions;
       return _groupSuggestions.where((t) => t.displayName.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
    } else {
       if (_searchQuery.isEmpty) return _systemTags;
       return _systemTags.where((t) => t.name.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
    }
  }

  Future<void> _toggleTag(TagRef ref) async {
    setState(() {
      if (_currentSelection.contains(ref)) {
        _currentSelection.remove(ref);
      } else {
        _currentSelection.add(ref);
      }
    });
  }
  
  Future<void> _adoptAndSelect(String tagName) async {
    // Logic: User clicked a suggestion or created new
    // Use TagService to adopt
    setState(() => _isLoading = true);
    final ref = await _tagService.adoptTag(_userId, tagName);
    
    // Refresh my tags to show it in the list
    _myTags = await _repo.fetchUserTags(_userId);
    
    setState(() {
      _isLoading = false;
      if (!_currentSelection.contains(ref)) _currentSelection.add(ref);
      
      // Clear search if created
      _searchQuery = "";
    });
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
          
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text("Tags", style: TypeTokens.heading),
                const Spacer(),
                TextButton(
                  onPressed: () => widget.onSave(_currentSelection),
                  child: const Text("Done", style: TextStyle(fontWeight: FontWeight.bold)),
                )
              ],
            ),
          ),
          
          // Search
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
               decoration: InputDecoration(
                 prefixIcon: const Icon(Icons.search),
                 hintText: "Search or create tag...",
                 filled: true,
                 fillColor: ColorTokens.surfaceSecondary,
                 border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                 contentPadding: const EdgeInsets.symmetric(horizontal: 16),
               ),
               onChanged: (val) => setState(() => _searchQuery = val),
               onSubmitted: (val) {
                 if (val.isNotEmpty) _adoptAndSelect(val); // Create/Adopt on enter
               },
            ),
          ),
          
          TabBar(
            controller: _tabController,
            labelColor: ColorTokens.brandPrimary,
            indicatorColor: ColorTokens.brandPrimary,
            unselectedLabelColor: ColorTokens.inkMuted,
            tabs: [
              const Tab(text: "My Tags"),
              Tab(text: widget.groupId != null ? "Group Ideas" : "Suggestions"),
            ],
          ),
          
          const Divider(height: 1),
          
          Expanded(
            child: _isLoading ? const Center(child: CircularProgressIndicator()) : TabBarView(
              controller: _tabController,
              children: [
                // 1. My Tags
                _buildMyTagsList(),
                
                // 2. Suggestions
                _buildSuggestionsList(),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildMyTagsList() {
    if (_filteredMyTags.isEmpty && _searchQuery.isNotEmpty) {
       return Center(
         child: ElevatedButton.icon(
           onPressed: () => _adoptAndSelect(_searchQuery),
           icon: const Icon(Icons.add),
           label: Text("Create '$_searchQuery'"),
         ),
       );
    }
  
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Wrap(
          spacing: 8, runSpacing: 8,
          children: _filteredMyTags.map((tag) {
             final isSelected = _currentSelection.any((s) => s.normalizedName == tag.normalizedName);
             return FilterChip(
               label: Text(tag.name),
               selected: isSelected,
               onSelected: (_) => _toggleTag(TagRef(ownerId: tag.ownerId, tagId: tag.id, name: tag.name, normalizedName: tag.normalizedName)),
               backgroundColor: ColorTokens.surfaceElevated,
               selectedColor: ColorTokens.brandPrimary.withOpacity(0.2),
               labelStyle: TextStyle(color: isSelected ? ColorTokens.brandPrimary : ColorTokens.inkPrimary),
             );
          }).toList(),
        ),
      ],
    );
  }
  
  Widget _buildSuggestionsList() {
    return ListView.builder(
      itemCount: _filteredSuggestions.length,
      itemBuilder: (context, index) {
         final item = _filteredSuggestions[index];
         String name = "";
         if (item is Tag) name = item.name;
         if (item is TagIndexEntry) name = item.displayName;
         
         final isAdopted = _myTags.any((t) => t.normalizedName == name.toLowerCase().trim());
         
         return ListTile(
           title: Text(name),
           trailing: isAdopted 
              ? const Icon(Icons.check, color: ColorTokens.brandPrimary)
              : OutlinedButton(
                  onPressed: () => _adoptAndSelect(name),
                  child: const Text("Use Tag"),
                ),
         );
      },
    );
  }
}
