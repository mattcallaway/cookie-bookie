
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:cookie_bookie/features/avatar/models/avatar_config.dart';
import 'package:cookie_bookie/features/avatar/models/avatar_catalog.dart';

class AvatarPainter extends CustomPainter {
  final AvatarConfig config;

  AvatarPainter(this.config);

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Setup normalized coordinate system (200x300 canvas)
    // Scale everything to fit the provided size
    final scale = math.min(size.width / 200, size.height / 300);
    canvas.save();
    canvas.translate((size.width - 200 * scale) / 2, (size.height - 300 * scale) / 2); // Center
    canvas.scale(scale);

    // Coordinate space: 0,0 to 200,300
    // Center X = 100
    
    // 2. Resolve Colors
    final skinColor = AvatarCatalog.getColor(config.skinToneId, fallback: const Color(0xFFD1A384));
    final hairColor = AvatarCatalog.getColor(config.hairColorId, fallback: const Color(0xFF6D4C41));
    final apronColor = AvatarCatalog.getColor(config.apronColorId, fallback: const Color(0xFF64B5F6));

    // 3. Draw Shadow
    _drawShadow(canvas);

    // 4. Draw Legs & Shoes
    _drawLegs(canvas, skinColor);

    // 5. Draw Torso (Shirt/Body)
    // For MVP, body is same as skin or simple white tee. Let's do a simple tee.
    _drawTorso(canvas, Colors.white);

    // 6. Draw Head & Neck
    _drawHead(canvas, skinColor);

    // 7. Draw Hair (Back)
    _drawHairBack(canvas, hairColor);
    
    // 8. Draw Face
    _drawFace(canvas);

    // 9. Draw Hair (Front/Bangs)
    _drawHairFront(canvas, hairColor);
    
    // 10. Draw Apron (if equipped)
    if (config.apronId != null) {
      _drawApron(canvas, apronColor);
    }
    
    // 11. Draw Arms & Hands (Front of Apron or Back? Usually Arms over body, Apron over Body)
    // Apron covers torso, so arms usually stick out. 
    // Let's draw arms AFTER torso but BEFORE apron if simple, or AFTER apron if holding things.
    // For holding accessories, Hands need to be top.
    _drawArms(canvas, skinColor);

    // 12. Draw Accessory
    if (config.equippedAccessoryId != null) {
      _drawAccessory(canvas, config.equippedAccessoryId!);
    }

    canvas.restore();
  }

  void _drawShadow(Canvas canvas) {
    canvas.drawOval(
      const Rect.fromLTWH(50, 270, 100, 20),
      Paint()..color = Colors.black12,
    );
  }

  void _drawLegs(Canvas canvas, Color skinColor) {
    final paint = Paint()..color = const Color(0xFF333333); // Dark pants default
    
    // Left Leg
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(70, 180, 25, 100), const Radius.circular(12)), paint);
    // Right Leg
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(105, 180, 25, 100), const Radius.circular(12)), paint);
    
    // Shoes
    final shoePaint = Paint()..color = Colors.black;
    canvas.drawOval(const Rect.fromLTWH(65, 270, 35, 15), shoePaint);
    canvas.drawOval(const Rect.fromLTWH(100, 270, 35, 15), shoePaint);
  }

  void _drawTorso(Canvas canvas, Color shirtColor) {
    // Simple rounded rect for body
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(60, 110, 80, 90), const Radius.circular(20)), 
      Paint()..color = shirtColor
    );
  }

  void _drawHead(Canvas canvas, Color skinColor) {
    // Neck
    canvas.drawRect(const Rect.fromLTWH(90, 100, 20, 20), Paint()..color = skinColor);
    
    // Head shape (Circleish)
    canvas.drawOval(const Rect.fromLTWH(65, 30, 70, 80), Paint()..color = skinColor);
    
    // Ears
    canvas.drawOval(const Rect.fromLTWH(55, 60, 15, 20), Paint()..color = skinColor); // L
    canvas.drawOval(const Rect.fromLTWH(130, 60, 15, 20), Paint()..color = skinColor); // R
  }

  void _drawFace(Canvas canvas) {
    // Eyes
    final eyePaint = Paint()..color = const Color(0xFF3E2723)..style = PaintingStyle.fill;
    canvas.drawCircle(const Offset(85, 65), 5, eyePaint);
    canvas.drawCircle(const Offset(115, 65), 5, eyePaint);
    
    // Smile (Path)
    final smilePaint = Paint()
      ..color = const Color(0xFF3E2723)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
      
    final smilePath = Path()
      ..moveTo(85, 80)
      ..quadraticBezierTo(100, 90, 115, 80);
    canvas.drawPath(smilePath, smilePaint);
    
    // Blush
    final blushPaint = Paint()..color = const Color(0x30E91E63);
    canvas.drawOval(const Rect.fromLTWH(75, 75, 12, 8), blushPaint);
    canvas.drawOval(const Rect.fromLTWH(113, 75, 12, 8), blushPaint);
  }

  void _drawHairBack(Canvas canvas, Color color) {
    final paint = Paint()..color = color;
    
    if (config.hairStyleId == 'bun') {
      canvas.drawCircle(const Offset(100, 30), 25, paint);
    } else if (config.hairStyleId == 'curls') {
       canvas.drawCircle(const Offset(90, 40), 20, paint);
       canvas.drawCircle(const Offset(110, 40), 20, paint);
       canvas.drawCircle(const Offset(100, 30), 20, paint);
    } else if (config.hairStyleId == 'swoop' || config.hairStyleId == 'short') {
       // Just base coverage
       canvas.drawRect(const Rect.fromLTWH(65, 30, 70, 70), paint);
    }
  }
  
  void _drawHairFront(Canvas canvas, Color color) {
    final paint = Paint()..color = color;

    if (config.hairStyleId == 'swoop') {
       final path = Path()
         ..moveTo(65, 50)
         ..quadraticBezierTo(100, 20, 135, 60) // swoop over forehead
         ..lineTo(135, 30) // top right
         ..lineTo(65, 30)  // top left
         ..close();
       canvas.drawPath(path, paint);
    } else if (config.hairStyleId == 'curls') {
       canvas.drawCircle(const Offset(70, 50), 10, paint);
       canvas.drawCircle(const Offset(130, 50), 10, paint);
       canvas.drawCircle(const Offset(100, 35), 15, paint);
    } 
    // Short hair just leaves forehead mostly open
  }

  void _drawArms(Canvas canvas, Color skinColor) {
    final paint = Paint()
      ..color = skinColor
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
      
    // Left Arm (down)
    canvas.drawLine(const Offset(60, 125), const Offset(40, 170), paint);

    // Right Arm (holding if accessory)
    if (config.equippedAccessoryId != null) {
      // Bent up to hold
      final path = Path()
        ..moveTo(140, 125)
        ..quadraticBezierTo(160, 150, 150, 160); // Simple bend
      canvas.drawPath(path, paint);
    } else {
      // Down neutral
      canvas.drawLine(const Offset(140, 125), const Offset(160, 170), paint);
    }
  }

  void _drawApron(Canvas canvas, Color color) {
    final paint = Paint()..color = color;
    final accentPaint = Paint()..color = Colors.white30;

    // Bib
    canvas.drawRect(const Rect.fromLTWH(80, 120, 40, 50), paint); 
    // Straps
    final strapPaint = Paint()..color = color ..strokeWidth = 4 ..style = PaintingStyle.stroke;
    canvas.drawLine(const Offset(80, 120), const Offset(80, 100), strapPaint); // L
    canvas.drawLine(const Offset(120, 120), const Offset(120, 100), strapPaint); // R

    // Skirt part
    final skirtPath = Path()
      ..moveTo(60, 170)
      ..lineTo(140, 170) // Waist
      ..lineTo(145, 230) // Bottom R
      ..lineTo(55, 230) // Bottom L
      ..close();
    canvas.drawPath(skirtPath, paint);

    if (config.apronId == 'bib_pocket') {
      canvas.drawRect(const Rect.fromLTWH(85, 185, 30, 25), accentPaint);
    }
  }

  void _drawAccessory(Canvas canvas, String id) {
    // Anchor point for right hand: roughly 150, 160
    canvas.save();
    canvas.translate(150, 150); 
    canvas.rotate(-0.5); // Tilted

    if (id == 'whisk') {
      final handle = Paint()..color = Colors.grey[800]! ..strokeWidth = 4;
      final wire = Paint()..color = Colors.grey[400]! ..style = PaintingStyle.stroke ..strokeWidth = 1.5;
      
      canvas.drawLine(const Offset(0, 0), const Offset(0, -20), handle); // Handle
      canvas.drawOval(const Rect.fromLTWH(-8, -45, 16, 25), wire); // Wires
    } else if (id == 'rolling_pin') {
      final wood = Paint()..color = const Color(0xFFD7CCC8) ..strokeWidth = 8 ..strokeCap = StrokeCap.round;
      canvas.drawLine(const Offset(0, 10), const Offset(0, -40), wood);
      // Handles
      final h = Paint()..color = const Color(0xFF8D6E63) ..strokeWidth = 4 ..strokeCap = StrokeCap.round;
      canvas.drawLine(const Offset(0, 15), const Offset(0, 20), h);
      canvas.drawLine(const Offset(0, -40), const Offset(0, -45), h);
    } else if (id == 'spoon') {
      final wood = Paint()..color = const Color(0xFF8D6E63);
       // Handle
      canvas.drawRect(const Rect.fromLTWH(-2, -30, 4, 30), wood);
      // Bowl
      canvas.drawOval(const Rect.fromLTWH(-6, -45, 12, 18), wood);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(AvatarPainter oldDelegate) {
    return oldDelegate.config != config;
  }
}
