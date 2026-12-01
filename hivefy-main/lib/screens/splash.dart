import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';

import '../components/glass.dart';

/// AURÉ splash: pure white backdrop, liquid-glass logo tile, soft entrance.
/// It is drawn as an overlay above [child] (the real app), so the app starts
/// loading underneath and nothing about its routing/state changes.
class AureSplash extends StatefulWidget {
  final Widget child;
  const AureSplash({super.key, required this.child});

  @override
  State<AureSplash> createState() => _AureSplashState();
}

class _AureSplashState extends State<AureSplash> with TickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );
  late final AnimationController _out = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  );
  Timer? _timer;
  bool _gone = false;

  @override
  void initState() {
    super.initState();
    _intro.forward();
    _timer = Timer(const Duration(milliseconds: 2100), () async {
      if (!mounted) return;
      await _out.forward();
      if (mounted) setState(() => _gone = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _intro.dispose();
    _out.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (!_gone)
          Positioned.fill(
            child: IgnorePointer(
              ignoring: _out.value > 0.6,
              child: FadeTransition(
                opacity: ReverseAnimation(_out),
                child: _buildSplash(),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSplash() {
    final logoAnim = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0.0, 0.65, curve: Curves.easeOutCubic),
    );
    final textAnim = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0.45, 1.0, curve: Curves.easeOut),
    );

    return Material(
      color: Colors.white,
      child: AureBackdrop(
        child: Stack(
          children: [
            // soft neutral glass orbs for depth (no hue)
            Positioned(
              top: -90,
              left: -70,
              child: _orb(260, 0.9),
            ),
            Positioned(
              bottom: -110,
              right: -80,
              child: _orb(300, 0.7),
            ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedBuilder(
                    animation: logoAnim,
                    builder: (context, child) {
                      final v = logoAnim.value;
                      return Opacity(
                        opacity: v,
                        child: Transform.scale(
                          scale: 0.86 + 0.14 * v,
                          child: child,
                        ),
                      );
                    },
                    child: Container(
                      width: 168,
                      height: 168,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(40),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x26000000),
                            blurRadius: 36,
                            offset: Offset(0, 16),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(40),
                        child: Image.asset(
                          'assets/icons/aure_logo.png',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 34),
                  FadeTransition(
                    opacity: textAnim,
                    child: const Column(
                      children: [
                        Text(
                          'AURÉ',
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w300,
                            letterSpacing: 12,
                            color: AureColors.ink,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          'MUSIC WITHOUT LIMITS',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 3.4,
                            color: AureColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _orb(double size, double alpha) {
    return ClipOval(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: alpha),
            border: Border.all(color: Colors.white, width: 1.5),
            boxShadow: const [
              BoxShadow(color: Color(0x0F000000), blurRadius: 40),
            ],
          ),
        ),
      ),
    );
  }
}
