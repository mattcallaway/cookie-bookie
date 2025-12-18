import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cookie_bookie/app/app.dart';
import 'package:cookie_bookie/shared/state/user_state.dart';
import 'package:cookie_bookie/features/groups/repositories/group_repository.dart';
import 'package:cookie_bookie/features/sharing/repositories/share_repository.dart';
import 'package:cookie_bookie/features/kitchen_cred/repositories/kitchen_cred_repository.dart';
import 'package:cookie_bookie/features/feedback/repositories/feedback_repository.dart';

void main() {
  runApp(
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserState()),
        ChangeNotifierProvider(create: (_) => GroupRepository()),
        ChangeNotifierProvider(create: (_) => ShareRepository()),
        ChangeNotifierProvider(create: (_) => KitchenCredRepository()),
        ProxyProvider<KitchenCredRepository, FeedbackRepository>(
          update: (_, credRepo, __) => FeedbackRepository(credRepo),
        ),
      ],
      child: const CookieBookieApp(),
    ),
  );
  );
}
