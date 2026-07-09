import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';

/// =======================================================
/// WORDWAR TILE
/// Single animated tile used in the game grid.
/// =======================================================

class TileWidget extends StatelessWidget {
  final String letter;
  final Color color;
  final bool isActive;
  final bool isFilled;
  final bool animate;
  final double size;
  final VoidCallback? onTap;

  const TileWidget({
    super.key,
    required this.letter,
    required this.color,
    required this.size,
    this.isActive = false,
    this.isFilled = false,
    this.animate = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasLetter = letter.isNotEmpty;

    return AnimatedScale(
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOutBack,
      scale: hasLetter ? 1.05 : 1,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        width: size,
        height: size,
        decoration: AppTheme.tileDecoration(
          color,
          isActive: isActive,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            splashColor: Colors.white.withValues(alpha: 0.08),
            highlightColor: Colors.transparent,
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 120),
                transitionBuilder: (child, animation) {
                  return ScaleTransition(
                    scale: animation,
                    child: FadeTransition(
                      opacity: animation,
                      child: child,
                    ),
                  );
                },
                child: Text(
                  letter,
                  key: ValueKey(letter),
                  style: GoogleFonts.inter(
                    fontSize: size * 0.44,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}