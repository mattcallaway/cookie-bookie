import 'dart:ui';

class ColorTokens {
  // Surface
  static const Color surfacePrimary = Color(0xFFFDFCF8); // Warm paper
  static const Color surfaceSecondary = Color(0xFFF4F1EA); // Slightly darker
  static const Color surfaceElevated = Color(0xFFFFFFFF); // Clean white for cards

  // Ink
  static const Color inkPrimary = Color(0xFF2D2A26); // Soft charcoal
  static const Color inkSecondary = Color(0xFF635F59); // Muted brown-grey
  static const Color inkMuted = Color(0xFF9E9A95); // Light grey

  // Accent
  static const Color accentWarm = Color(0xFFE29578); // Terracotta/Peach
  static const Color accentCool = Color(0xFF457B9D); // Slate/Denim
  static const Color accentPlayful = Color(0xFFFFB5A7); // Pastel Red/Pink

  // Feedback
  static const Color feedbackNeutral = Color(0xFF8D99AE); // Grey Blue
  static const Color feedbackAffirmation = Color(0xFF81B29A); // Sage Green
  static const Color feedbackWarning = Color(0xFFE07A5F); // Warm Orange (using accent warm)
  static const Color feedbackError = Color(0xFFD05353); // Soft Red (Brick)
  
  // Aliases for new components
  static const Color brandPrimary = accentWarm;
  static const Color feedbackDestructive = feedbackError;
  static const Color strokeLight = surfaceSecondary;
}
