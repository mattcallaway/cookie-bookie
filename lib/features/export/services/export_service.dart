import 'dart:convert';
import 'dart:io';
import 'package:cookie_bookie/features/feedback/repositories/feedback_repository.dart';
import 'package:cookie_bookie/features/recipes/repositories/recipe_repository.dart';
import 'package:cookie_bookie/shared/state/user_state.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class ExportService {
  final RecipeRepository _recipeRepo;
  final FeedbackRepository _feedbackRepo;
  final UserState _userState;

  ExportService(this._recipeRepo, this._feedbackRepo, this._userState);

  Future<void> exportData({
    bool includeRecipes = true,
    bool includeFeedback = true,
    bool includeProfile = true,
  }) async {
    final userId = _userState.currentUser?.uid;
    if (userId == null) throw Exception("Not logged in");

    final Map<String, dynamic> exportData = {
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
    };

    if (includeProfile) {
      exportData['user'] = {
        'uid': userId, // Safe to export UID? Yes, it's public mostly.
        'pronouns': _userState.pronouns,
        'avatarConfig': _userState.avatarConfig,
      };
    }

    if (includeRecipes) {
      final recipes = await _recipeRepo.fetchOwnedRecipes(userId);
      exportData['recipes'] = recipes.map((r) => r.toMap()).toList();
    }

    if (includeFeedback) {
      final feedback = await _feedbackRepo.fetchMyFeedback(userId);
      exportData['contributions'] = feedback.map((f) => {
         'id': f.id,
         'type': f.type.toString(),
         'targetId': f.targetId,
         'targetType': f.targetType.toString(),
         'createdAt': f.createdAt.toIso8601String(),
      }).toList();
    }

    // Generate File
    final jsonString = jsonEncode(exportData);
    final directory = await getApplicationDocumentsDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final file = File('${directory.path}/cookie_bookie_export_$timestamp.json');
    
    await file.writeAsString(jsonString);

    // Share
    await Share.shareXFiles([XFile(file.path)], text: 'My Cookie Bookie Data');
  }
}
