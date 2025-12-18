import 'package:flutter/material.dart';
import 'package:cookie_bookie/theme/color_tokens.dart';

class AvatarDisplay extends StatelessWidget {
  final Map<String, dynamic> config;
  final double size;

  const AvatarDisplay({
    super.key,
    required this.config,
    this.size = 120,
  });

  Color _parseColor(String? colorStr) {
    if (colorStr == null) return ColorTokens.accentWarm;
    try {
      return Color(int.parse(colorStr.replaceFirst('#', '0xFF')));
    } catch (_) {
      return ColorTokens.accentWarm;
    }
  }

  @override
  Widget build(BuildContext context) {
    final skinColor = _parseColor(config['skinTone']);
    final hairColor = _parseColor(config['hairColor']);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: ColorTokens.surfaceSecondary,
        shape: BoxShape.circle,
        border: Border.all(color: ColorTokens.surfaceElevated, width: 4),
        boxShadow: [
           BoxShadow(
             color: Colors.black.withOpacity(0.05),
             blurRadius: 10,
             offset: const Offset(0, 4),
           )
        ]
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Simple geometric abstraction for now
          // Head
          CircleAvatar(
            radius: size * 0.35,
            backgroundColor: skinColor,
          ),
          // Hair (Simple top arc)
          Positioned(
            top: size * 0.15,
            child: Container(
              width: size * 0.6,
              height: size * 0.2,
              decoration: BoxDecoration(
                color: hairColor,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(size),
                  topRight: Radius.circular(size),
                ),
              ),
            ),
          ),
          // Eyes
          Positioned(
             top: size * 0.45,
             left: size * 0.35,
             child: Container(width: 6, height: 6, decoration: const BoxDecoration(color: ColorTokens.inkPrimary, shape: BoxShape.circle)),
          ),
          Positioned(
             top: size * 0.45,
             right: size * 0.35,
             child: Container(width: 6, height: 6, decoration: const BoxDecoration(color: ColorTokens.inkPrimary, shape: BoxShape.circle)),
          ),
          // Smile
           Positioned(
             bottom: size * 0.35,
             child: Container(
               width: 20,
               height: 10,
               decoration: const BoxDecoration(
                 border: Border(bottom: BorderSide(color: ColorTokens.inkPrimary, width: 2)),
               ),
             ),
          ),
        ],
      ),
    );
  }
}
