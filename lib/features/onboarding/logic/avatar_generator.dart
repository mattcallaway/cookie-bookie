import 'dart:math';
import 'package:cookie_bookie/theme/color_tokens.dart';
import 'dart:ui';

class AvatarGenerator {
  static const List<String> _skinTones = [
    '#F8D9CE', // Light
    '#E0AC69', // Medium
    '#8D5524', // Dark
    '#FFB5A7', // Pink (Fantasy)
    '#81B29A', // Green (Fantasy)
    '#457B9D', // Blue (Fantasy)
  ];

  static const List<String> _hairColors = [
    '#2D2A26', // Black
    '#635F59', // Brown
    '#E29578', // Red
    '#F2CC8F', // Blonde
    '#A0C3D2', // Silver/Blue
  ];

  static Map<String, dynamic> generateRandom() {
    final random = Random();
    return {
      'skinTone': _skinTones[random.nextInt(_skinTones.length)],
      'hairColor': _hairColors[random.nextInt(_hairColors.length)],
      'accessory': random.nextBool() ? 'Glasses' : 'None',
      // Add more layers here as needed
    };
  }
}
