import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cookie_bookie/shared/state/user_state.dart';
import 'package:cookie_bookie/features/auth/screens/welcome_screen.dart';
import 'package:cookie_bookie/app/scaffold_shell.dart';

class AppWrapper extends StatelessWidget {
  const AppWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final userState = context.watch<UserState>();

    if (userState.isFirstRun) {
      return const WelcomeScreen();
    }
    
    return const ScaffoldShell();
  }
}
