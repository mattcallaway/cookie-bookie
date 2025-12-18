import 'package:flutter/material.dart';
import 'color_tokens.dart';

class TypeTokens {
  static const TextStyle heading = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: ColorTokens.inkPrimary,
    letterSpacing: -0.5,
  );

  static const TextStyle body = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: ColorTokens.inkPrimary,
    height: 1.5,
  );

  static const TextStyle label = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: ColorTokens.inkSecondary,
  );

  static const TextStyle helper = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: ColorTokens.inkMuted,
  );

  static const TextStyle reassurance = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: ColorTokens.feedbackAffirmation,
  );
  
  static const TextStyle invitation = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: ColorTokens.accentWarm,
  );
}
