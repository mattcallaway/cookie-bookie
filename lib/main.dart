import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cookie_bookie/app/app.dart';
import 'package:cookie_bookie/shared/state/user_state.dart';
import 'package:cookie_bookie/features/groups/repositories/group_repository.dart';
import 'package:cookie_bookie/features/sharing/repositories/share_repository.dart';
import 'package:cookie_bookie/features/kitchen_cred/repositories/kitchen_cred_repository.dart';
import 'package:cookie_bookie/features/feedback/repositories/feedback_repository.dart';
import 'package:cookie_bookie/features/organization/repositories/vocab_repository.dart';
import 'package:cookie_bookie/features/organization/services/taxonomy_seeder.dart';

import 'package:cookie_bookie/features/auth/repositories/auth_repository.dart';
import 'package:cookie_bookie/features/recipes/repositories/recipe_repository.dart';
import 'package:cookie_bookie/features/export/services/export_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    MultiProvider(
      providers: [
        Provider<AuthRepository>(create: (_) => AuthRepository()),
        Provider<VocabRepository>(create: (_) => VocabRepository()), // Added
        ChangeNotifierProxyProvider<AuthRepository, UserState>(
          create: (context) => UserState(context.read<AuthRepository>()),
          update: (_, auth, previous) => previous ?? UserState(auth),
        ),
        ChangeNotifierProvider(create: (_) => RecipeRepository()),
        ChangeNotifierProvider(create: (_) => GroupRepository()),
        ChangeNotifierProvider(create: (_) => ShareRepository()),
        ChangeNotifierProvider(create: (_) => KitchenCredRepository()),
        ProxyProvider<KitchenCredRepository, FeedbackRepository>(
          update: (_, credRepo, __) => FeedbackRepository(credRepo),
        ),
        ProxyProvider3<RecipeRepository, FeedbackRepository, UserState, ExportService>(
           update: (_, recipeRepo, feedbackRepo, userState, __) => 
               ExportService(recipeRepo, feedbackRepo, userState),
        ),
      ],
      child: const CookieBookieApp(),
    ),
  );
  
  // Dev Seeding (Fire & Forget)
  TaxonomySeeder(VocabRepository()).seedIfEmpty(); 
}
