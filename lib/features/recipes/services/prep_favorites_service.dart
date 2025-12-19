import 'package:shared_preferences/shared_preferences.dart';

class PrepFavoritesService {
  static const String _keyFavorites = 'prep_favorites';
  
  static Future<List<String>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_keyFavorites) ?? [];
  }
  
  static Future<void> toggleFavorite(String action) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = prefs.getStringList(_keyFavorites) ?? [];
    
    if (favorites.contains(action)) {
      favorites.remove(action);
    } else {
      favorites.add(action);
    }
    
    await prefs.setStringList(_keyFavorites, favorites);
  }
}
