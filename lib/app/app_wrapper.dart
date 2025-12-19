import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cookie_bookie/shared/state/user_state.dart';
import 'package:cookie_bookie/features/auth/screens/welcome_screen.dart';
import 'package:cookie_bookie/features/avatar/screens/avatar_setup_screen.dart';
import 'package:cookie_bookie/app/scaffold_shell.dart';

class AppWrapper extends StatelessWidget {
  const AppWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final userState = context.watch<UserState>();
    debugPrint("AppWrapper: Build. isLoggedIn: ${userState.isLoggedIn}, isFirstRun: ${userState.isFirstRun}");

    if (!userState.isLoggedIn) {
      return const WelcomeScreen();
    }

    if (userState.isFirstRun) {
      // User created account but didn't finish onboarding.
      // Redirect to Avatar Setup (or generic onboarding entry).
      // For now, let's assume we re-route to Welcome, but verify Welcome handles this case? 
      // Actually, WelcomeScreen leads to Signup. If already logged in, we shouldn't show Welcome.
      // We should show the Setup Screen directly.
      // But we don't have direct access here easily without importing specific onboarding screens.
      // Let's import AvatarSetupScreen stub if it exists or define a route.
      // Assuming 'AvatarSetupScreen' exists from previous tasks.
      // Looking at file list... 'features/onboarding/screens/avatar_setup_screen.dart' was in task list.
      // I'll import it.
      return const AvatarSetupScreen();
    }
    
    return const ScaffoldShell();
  }
}
