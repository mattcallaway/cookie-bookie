import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cookie_bookie/main.dart';
import 'package:cookie_bookie/app/app.dart';

import 'package:provider/provider.dart';
import 'package:cookie_bookie/shared/state/user_state.dart';
import 'package:cookie_bookie/features/auth/screens/signup_screen.dart';

void main() {
  testWidgets('App renders Welcome Screen by default on first run', (WidgetTester tester) async {
    // Build our app with the necessary Provider
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => UserState(),
        child: const CookieBookieApp(),
      ),
    );

    // Verify Welcome Screen is shown
    expect(find.text('Cookie Bookie'), findsOneWidget);
    expect(find.text('Continue with Email'), findsOneWidget);
    expect(find.text('Log In'), findsOneWidget);

    // Verify Home is NOT shown yet
    expect(find.text('Quiet in here. Start a collection?'), findsNothing);
  });

  testWidgets('Can navigate to Signup', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => UserState(),
        child: const CookieBookieApp(),
      ),
    );
    await tester.pumpAndSettle(); // Ensure everything is settled

    // Debug: Ensure we still see it
    expect(find.text('Continue with Email'), findsOneWidget);
    
    await tester.tap(find.text('Continue with Email'));
    await tester.pumpAndSettle();
    
    // Check if the screen widget is present (verified)
    expect(find.byType(SignupScreen), findsOneWidget);
  });
}
