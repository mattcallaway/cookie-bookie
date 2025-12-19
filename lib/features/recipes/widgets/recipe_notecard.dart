import 'package:flutter/material.dart';
import 'package:cookie_bookie/features/recipes/models/recipe.dart';
import 'package:cookie_bookie/theme/color_tokens.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';
import 'dart:math' as math;

class RecipeNotecard extends StatefulWidget {
  final Recipe recipe;
  final VoidCallback onTap;
  final double rotationAngle;

  const RecipeNotecard({
    super.key,
    required this.recipe,
    required this.onTap,
    this.rotationAngle = 0,
  });

  @override
  State<RecipeNotecard> createState() => _RecipeNotecardState();
}

class _RecipeNotecardState extends State<RecipeNotecard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _liftAnimation;
  late Animation<double> _rotateAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 200));
    
    _liftAnimation = Tween<double>(begin: 0, end: -24).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    
    // Rotate slightly more (3-6 degrees)
    _rotateAnimation = Tween<double>(begin: 0, end: -0.08).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() async {
    if (_controller.isAnimating || _controller.isCompleted) return;

    // 1. Play "Pull" animation
    await _controller.forward();
    
    // 2. Brief delay
    await Future.delayed(const Duration(milliseconds: 100));

    // 3. Navigation
    widget.onTap();

    // 4. Reset (after nav returns)
    // We wait a bit to ensure the transition off-screen has started
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) _controller.reverse();
    });
  }

  String _getIngredientPreview() {
    if (widget.recipe.ingredients.isEmpty) return "";
    final first = widget.recipe.ingredients.first['text'] as String? ?? "";
    if (widget.recipe.ingredients.length > 1) {
      return "$first + ${widget.recipe.ingredients.length - 1} more";
    }
    return first;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleTap,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Transform(
            alignment: Alignment.bottomCenter,
            transform: Matrix4.identity()
              ..translate(0.0, _liftAnimation.value)
              ..rotateZ(widget.rotationAngle + _rotateAnimation.value),
            child: Hero(
              tag: 'card_${widget.recipe.id}',
              flightShuttleBuilder: (flightContext, animation, direction, fromContext, toContext) {
                 // Keep the card visual during flight, simple Material
                 return Material(
                   color: ColorTokens.surfacePrimary,
                   borderRadius: BorderRadius.circular(12),
                   child: fromContext.widget,
                 );
              },
              child: Material(
                color: Colors.transparent,
                child: Container(
                  height: 180, // Fixed height for consistent stacking
                  margin: EdgeInsets.zero, // Width controlled by parent
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDFCF8), // Warm paper
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16), bottom: Radius.circular(4)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.12),
                        offset: const Offset(0, 4),
                        blurRadius: 16,
                      ),
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        offset: const Offset(0, 1),
                        blurRadius: 2,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min, // Hug content
                    children: [
                      // Title (Primary)
                      Text(
                        widget.recipe.title,
                        style: TypeTokens.heading.copyWith(
                          fontSize: 24, 
                          height: 1.1,
                          letterSpacing: -0.5,
                          color: ColorTokens.inkPrimary
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      
                      const SizedBox(height: 8),

                      // Ingredient Preview (Muted, 1 line)
                      Text(
                        _getIngredientPreview(),
                        style: TypeTokens.helper.copyWith(
                          color: ColorTokens.inkMuted,
                          fontSize: 14,
                          fontStyle: FontStyle.italic
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
