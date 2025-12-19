import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cookie_bookie/theme/color_tokens.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';
import 'package:cookie_bookie/features/groups/repositories/group_repository.dart';
import 'package:cookie_bookie/features/recipes/repositories/recipe_repository.dart';
import 'package:cookie_bookie/features/recipes/models/recipe.dart';
import 'package:cookie_bookie/shared/state/user_state.dart';
import 'package:cookie_bookie/features/groups/screens/group_detail_screen.dart';
// import 'package:cookie_bookie/features/recipes/screens/recipe_detail_screen.dart'; // Need to impl or stub nav

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Local State for Feeds
  List<Recipe> _newRecipes = [];
  List<ActivityItem> _activityFeed = [];
  bool _isLoadingFeeds = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    // Defer fetch until after frame to access context/providers safely if needed
    WidgetsBinding.instance.addPostFrameCallback((_) {
       _refreshAll();
    });
  }
  
  Future<void> _refreshAll() async {
    setState(() { _isLoadingFeeds = true; _error = null; });
    
    try {
       final userState = context.read<UserState>();
       if (!userState.isLoggedIn) {
          setState(() { _isLoadingFeeds = false; });
          return;
       }
       
       // 1. Ensure Groups are valid
       // GroupRepository should be listening, but let's check
       final groupRepo = context.read<GroupRepository>();
       // Assuming GroupRepo updates automatically via Stream in AppWrapper or elsewhere.
       // If not, we might need a manual fetch trigger if it wasn't a stream.
       // The existing GroupRepo had `listenToGroups`. Let's assume it's active.
       // We'll use whatever is in `groupRepo.myGroups`. 
       // If empty, we might wait a bit or just show empty.
       
       final groupIds = groupRepo.myGroups.map((g) => g.id).toList();
       
       if (groupIds.isNotEmpty) {
          final recipeRepo = context.read<RecipeRepository>();
          
          final results = await Future.wait([
             recipeRepo.fetchGroupRecipes(groupIds),
             recipeRepo.fetchRecentGroupActivity(groupIds),
          ]);
          
          if (mounted) {
            setState(() {
              _newRecipes = results[0] as List<Recipe>;
              _activityFeed = results[1] as List<ActivityItem>;
              _isLoadingFeeds = false;
            });
          }
       } else {
          if (mounted) setState(() => _isLoadingFeeds = false);
       }
       
    } catch (e) {
      debugPrint("Home refresh error: $e");
      if (mounted) setState(() { _error = "Couldn't load updates"; _isLoadingFeeds = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final groupRepo = context.watch<GroupRepository>();
    final myGroups = groupRepo.myGroups;

    return Scaffold(
      backgroundColor: ColorTokens.surfacePrimary,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Home", style: TypeTokens.heading),
            if (myGroups.isNotEmpty)
              Text("What's new in your groups", style: TypeTokens.helper.copyWith(fontSize: 12, color: ColorTokens.inkMuted)),
          ],
        ),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.search)), // Stub
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshAll,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 80),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. My Groups
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Row(
                  children: [
                    Text("My Groups", style: TypeTokens.label),
                    const Spacer(),
                    if (myGroups.isNotEmpty)
                      GestureDetector(
                        onTap: () {}, // TODO: Navigate to Groups List
                        child: const Text("View all", style: TextStyle(color: ColorTokens.brandPrimary, fontWeight: FontWeight.bold)),
                      ),
                  ],
                ),
              ),
              
              if (myGroups.isEmpty && !_isLoadingFeeds)
                _buildEmptyGroupsState()
              else
                SizedBox(
                  height: 120, // Height for cards
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: myGroups.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final group = myGroups[index];
                      return GestureDetector(
                        onTap: () {
                           Navigator.push(context, MaterialPageRoute(builder: (_) => GroupDetailScreen(groupId: group.id)));
                        },
                        child: Container(
                          width: 200,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: ColorTokens.surfaceElevated,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: ColorTokens.strokeLight),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(group.name, style: TypeTokens.label, maxLines: 1, overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 4),
                              Text("${group.members.length} members", style: TypeTokens.helper.copyWith(color: ColorTokens.inkMuted)),
                              const Spacer(),
                              // Activity Badges (Stubbed visual)
                              Row(
                                children: [
                                  // const Icon(Icons.restaurant, size: 14, color: ColorTokens.brandPrimary),
                                  // const SizedBox(width: 4),
                                  // Text("2", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                ],
                              )
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                
              const SizedBox(height: 24),
              
              // 2. New Recipes
              _buildSectionHeader("New Recipes"),
              if (_isLoadingFeeds)
                 const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()))
              else if (_newRecipes.isEmpty)
                 _buildEmptySection("No new recipes recently.")
              else 
                 ListView.separated(
                   shrinkWrap: true,
                   physics: const NeverScrollableScrollPhysics(),
                   padding: const EdgeInsets.symmetric(horizontal: 16),
                   itemCount: _newRecipes.length,
                   separatorBuilder: (_, __) => const Divider(height: 1),
                   itemBuilder: (context, index) {
                     final recipe = _newRecipes[index];
                     return ListTile(
                       contentPadding: EdgeInsets.zero,
                       title: Text(recipe.title, style: TypeTokens.body.copyWith(fontWeight: FontWeight.w600)),
                       subtitle: Text("In a group • 2h ago"), // TODO: Resolve Group Name & Relative Time
                       trailing: const Icon(Icons.chevron_right, color: ColorTokens.inkMuted),
                       onTap: () {
                          // Navigator.push(context, MaterialPageRoute(builder: (_) => RecipeDetailScreen(recipeId: recipe.id)));
                       },
                     );
                   },
                 ),

              const SizedBox(height: 24),

              // 3. Activity (Notes & Suggestions)
              _buildSectionHeader("Activity & Notes"),
              if (_isLoadingFeeds)
                 const SizedBox.shrink() // Already showing spinner above usually
              else if (_activityFeed.isEmpty)
                 _buildEmptySection("No new notes or suggestions.")
              else 
                 ListView.separated(
                   shrinkWrap: true,
                   physics: const NeverScrollableScrollPhysics(),
                   padding: const EdgeInsets.symmetric(horizontal: 16),
                   itemCount: _activityFeed.length,
                   separatorBuilder: (_, __) => const SizedBox(height: 8),
                   itemBuilder: (context, index) {
                     final item = _activityFeed[index];
                     final isNote = item.type == ActivityType.note;
                     return Container(
                       padding: const EdgeInsets.all(12),
                       decoration: BoxDecoration(
                         color: ColorTokens.surfaceSecondary,
                         borderRadius: BorderRadius.circular(8),
                       ),
                       child: Row(
                         crossAxisAlignment: CrossAxisAlignment.start,
                         children: [
                           Icon(
                             isNote ? Icons.sticky_note_2 : Icons.lightbulb, 
                             size: 20, 
                             color: isNote ? ColorTokens.accentCool : ColorTokens.accentWarm
                           ),
                           const SizedBox(width: 12),
                           Expanded(
                             child: Column(
                               crossAxisAlignment: CrossAxisAlignment.start,
                               children: [
                                 Text(item.title, style: TypeTokens.body, maxLines: 2, overflow: TextOverflow.ellipsis),
                                 const SizedBox(height: 4),
                                 Text(
                                    "${isNote ? 'Note' : 'Suggestion'} on ${item.subtitle}", 
                                    style: TypeTokens.helper.copyWith(color: ColorTokens.inkMuted)
                                 ),
                               ],
                             ),
                           )
                         ],
                       ),
                     );
                   },
                 ),

               const SizedBox(height: 24),

               // 4. Messages (Placeholder)
               _buildSectionHeader("Messages"),
               Padding(
                 padding: const EdgeInsets.symmetric(horizontal: 16),
                 child: Container(
                   padding: const EdgeInsets.all(16),
                   decoration: BoxDecoration(
                      border: Border.all(color: ColorTokens.strokeLight),
                      borderRadius: BorderRadius.circular(12),
                   ),
                   child: Row(
                     children: [
                       const Icon(Icons.forum_outlined, color: ColorTokens.inkMuted),
                       const SizedBox(width: 16),
                       const Text("Messaging coming soon", style: TextStyle(color: ColorTokens.inkMuted)),
                     ],
                   ),
                 ),
               ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildEmptyGroupsState() {
     return Center(
       child: Padding(
         padding: const EdgeInsets.all(24.0),
         child: Column(
           children: [
             const Text("You're not in any groups yet.", style: TextStyle(color: ColorTokens.inkMuted)),
             TextButton(onPressed: () {}, child: const Text("Join or Create Group")) // Stub to Manage
           ],
         ),
       ),
     );
  }
  
  Widget _buildEmptySection(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(text, style: const TextStyle(color: ColorTokens.inkMuted, fontStyle: FontStyle.italic)),
    );
  }
  
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Text(title, style: TypeTokens.label),
    );
  }
}
