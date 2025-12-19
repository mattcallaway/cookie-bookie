
import 'package:flutter/material.dart';
import 'package:cookie_bookie/features/avatar/models/avatar_config.dart';
import 'package:cookie_bookie/features/avatar/rendering/avatar_painter.dart';

class AvatarWidget extends StatelessWidget {
  final AvatarConfig config;
  final double width;
  final double height;
  final Color? backgroundColor;

  const AvatarWidget({
    super.key,
    required this.config,
    this.width = 200,
    this.height = 300,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      color: backgroundColor,
      child: CustomPaint(
        painter: AvatarPainter(config),
        size: Size(width, height),
      ),
    );
  }
}
