import 'package:flutter/material.dart';
import 'color_tokens.dart';
import 'type_tokens.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: ColorTokens.surfacePrimary,
      colorScheme: ColorScheme.fromSeed(
        seedColor: ColorTokens.accentWarm,
        surface: ColorTokens.surfacePrimary,
        onSurface: ColorTokens.inkPrimary,
        primary: ColorTokens.accentWarm,
        secondary: ColorTokens.accentCool,
        error: ColorTokens.feedbackError,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: ColorTokens.surfaceSecondary,
        indicatorColor: ColorTokens.accentWarm.withOpacity(0.3),
        labelTextStyle: WidgetStateProperty.all(TypeTokens.label.copyWith(fontSize: 12)),
      ),
      textTheme: const TextTheme(
        headlineLarge: TypeTokens.heading,
        bodyLarge: TypeTokens.body,
        bodyMedium: TypeTokens.body,
        labelLarge: TypeTokens.label,
      ),
    );
  }
}
