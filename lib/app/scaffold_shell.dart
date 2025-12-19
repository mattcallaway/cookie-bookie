import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../features/home/screens/home_screen.dart';
import '../features/recipes/screens/recipes_screen.dart';
import '../features/add/screens/add_entry_screen.dart';
import '../features/groups/screens/groups_screen.dart';
import '../features/me/screens/me_screen.dart';
import '../theme/color_tokens.dart';

// Recipe Creation Injection
import '../features/recipes/screens/recipe_assembly_screen.dart';
import '../features/recipes/controllers/recipe_draft_controller.dart';
import '../features/recipes/repositories/recipe_repository.dart';
import '../shared/state/user_state.dart';

class ScaffoldShell extends StatefulWidget {
  const ScaffoldShell({super.key});

  @override
  State<ScaffoldShell> createState() => _ScaffoldShellState();
}

class _ScaffoldShellState extends State<ScaffoldShell> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    RecipesScreen(),
    AddEntryScreen(), // DEPRECATED: Unreachable via tab tap now
    GroupsScreen(),
    MeScreen(),
  ];

  void _onTabTapped(int index) {
    // Intercept "Add" tab (Index 2)
    if (index == 2) {
      _openAddFlow();
      return; 
    }
    
    setState(() {
      _currentIndex = index;
    });
  }
  
  void _openAddFlow() {
      final userState = context.read<UserState>();
      final repo = context.read<RecipeRepository>();
      
      if (!userState.isLoggedIn) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please sign in to add recipes.")));
        return;
      }

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ChangeNotifierProvider(
            create: (_) => RecipeDraftController(
               repository: repo,
               userId: userState.currentUserId,
            ),
            child: const RecipeAssemblyScreen(),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _onTabTapped,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Recipes',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline),
            selectedIcon: Icon(Icons.add_circle),
            label: 'Add',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Groups',
          ),
          NavigationDestination(
            icon: Icon(Icons.face_outlined),
            selectedIcon: Icon(Icons.face),
            label: 'Me',
          ),
        ],
      ),
    );
  }
}
