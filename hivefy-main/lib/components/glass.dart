import 'dart:ui';

import 'package:flutter/material.dart';

/// AURÉ design tokens — Pure White Liquid Glass.
/// Neutral only: no brand hue, no colourful gradients.
class AureColors {
  AureColors._();

  static const Color bg = Color(0xFFF5F6F8);
  static const Color bgTop = Color(0xFFFFFFFF);
  static const Color ink = Color(0xFF14161A);
  static const Color inkSoft = Color(0xFF4A4F57);
  static const Color muted = Color(0xFF8A9099);
  static const Color hairline = Color(0x1F14161A);
  static const Color glassFill = Color(0xA3FFFFFF);
  static const Color glassFillStrong = Color(0xCCFFFFFF);
  static const Color glassBorder = Color(0xE6FFFFFF);
  static const Color glassShadow = Color(0x14000000);
  static const Color danger = Color(0xFFB3261E);
}

/// Soft white backdrop (white -> pale grey, neutral).
class AureBackdrop extends StatelessWidget {
  final Widget child;
  const AureBackdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AureColors.bgTop, AureColors.bg],
        ),
      ),
      child: child,
    );
  }
}

/// Frosted glass surface: blur + translucent white + white border + soft
/// top-left highlight and drop shadow.
class GlassCard extends StatelessWidget {
  final Widget? child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double radius;
  final double blur;
  final bool strong;
  final double? width;
  final double? height;
  final VoidCallback? onTap;

  const GlassCard({
    super.key,
    this.child,
    this.padding,
    this.margin,
    this.radius = 20,
    this.blur = 18,
    this.strong = false,
    this.width,
    this.height,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final br = BorderRadius.circular(radius);
    Widget card = ClipRRect(
      borderRadius: br,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          width: width,
          height: height,
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: br,
            color: strong ? AureColors.glassFillStrong : AureColors.glassFill,
            border: Border.all(color: AureColors.glassBorder, width: 1),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: strong ? 0.9 : 0.75),
                Colors.white.withValues(alpha: strong ? 0.6 : 0.35),
              ],
            ),
          ),
          child: child,
        ),
      ),
    );

    card = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: br,
        boxShadow: const [
          BoxShadow(
            color: AureColors.glassShadow,
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: card,
    );

    if (onTap != null) {
      card = GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: card,
      );
    }
    if (margin != null) card = Padding(padding: margin!, child: card);
    return card;
  }
}
