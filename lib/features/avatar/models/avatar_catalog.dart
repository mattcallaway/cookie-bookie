
import 'package:flutter/material.dart';

class AvatarOption {
  final String id;
  final String label;
  final Color? color; // For swatches
  final bool isFantasy;

  const AvatarOption({
    required this.id,
    required this.label,
    this.color,
    this.isFantasy = false,
  });
}

class AvatarCatalog {
  // --- Skin Tones ---
  static const List<AvatarOption> skinTones = [
    AvatarOption(id: 'skin_1', label: 'Pale', color: Color(0xFFFFDFC4)),
    AvatarOption(id: 'skin_2', label: 'Light', color: Color(0xFFF0D5BE)),
    AvatarOption(id: 'skin_3', label: 'Medium', color: Color(0xFFD1A384)), // Default
    AvatarOption(id: 'skin_4', label: 'Tan', color: Color(0xFF9E7356)),
    AvatarOption(id: 'skin_5', label: 'Deep', color: Color(0xFF5C3E2E)),
    AvatarOption(id: 'fantasy_blue', label: 'Frost', color: Color(0xFFB0E0E6), isFantasy: true),
    AvatarOption(id: 'fantasy_green', label: 'Mint', color: Color(0xFFBCEDCA), isFantasy: true),
  ];

  // --- Hair Colors ---
  static const List<AvatarOption> hairColors = [
    AvatarOption(id: 'hair_black', label: 'Black', color: Color(0xFF2C2C2C)),
    AvatarOption(id: 'hair_brown', label: 'Brown', color: Color(0xFF6D4C41)),
    AvatarOption(id: 'hair_blonde', label: 'Blonde', color: Color(0xFFE6CE83)),
    AvatarOption(id: 'hair_red', label: 'Red', color: Color(0xFFA54536)),
    AvatarOption(id: 'hair_white', label: 'Silver', color: Color(0xFFE0E0E0)),
    AvatarOption(id: 'hair_pink', label: 'Cotton Candy', color: Color(0xFFF8BBD0), isFantasy: true),
    AvatarOption(id: 'hair_blue', label: 'Electric', color: Color(0xFF00B0FF), isFantasy: true),
  ];
  
  // --- Hair Styles ---
  static const List<AvatarOption> hairStyles = [
    AvatarOption(id: 'swoop', label: 'Swoop'),
    AvatarOption(id: 'bun', label: 'Bun'),
    AvatarOption(id: 'curls', label: 'Curls'),
    AvatarOption(id: 'short', label: 'Short'),
  ];

  // --- Aprons ---
  static const List<AvatarOption> apronStyles = [
    AvatarOption(id: 'bib_classic', label: 'Classic'),
    AvatarOption(id: 'bib_pocket', label: 'Pocket'),
  ];
  
  // --- Apron Colors ---
  static const List<AvatarOption> apronColors = [
    AvatarOption(id: 'blue_classic', label: 'Blue', color: Color(0xFF64B5F6)),
    AvatarOption(id: 'red_classic', label: 'Red', color: Color(0xFFE57373)),
    AvatarOption(id: 'green_forest', label: 'Forest', color: Color(0xFF81C784)),
    AvatarOption(id: 'yellow_sunny', label: 'Sunny', color: Color(0xFFFFF176)),
  ];

  // --- Accessories ---
  static const List<AvatarOption> accessories = [
    AvatarOption(id: 'whisk', label: 'Whisk'),
    AvatarOption(id: 'rolling_pin', label: 'Roller'),
    AvatarOption(id: 'spoon', label: 'Spoon'),
  ];


  // --- Helper Lookups ---
  static Color getColor(String id, {Color fallback = Colors.grey}) {
    // Search all color lists
    final allColors = [...skinTones, ...hairColors, ...apronColors];
    final match = allColors.firstWhere((opt) => opt.id == id, orElse: () => AvatarOption(id: 'err', label: 'err', color: fallback));
    return match.color ?? fallback;
  }
}
