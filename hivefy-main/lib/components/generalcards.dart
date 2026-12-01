import 'package:flutter/material.dart';

import 'glass.dart';

/// Glass info card shown while the home feed is loading.
class GeneralCards extends StatelessWidget {
  final String iconPath;
  final String title;
  final String content;
  final VoidCallback? onClose;

  const GeneralCards({
    super.key,
    this.iconPath = 'assets/icons/artist.png',
    this.title = 'Fresh sounds, every day',
    this.content =
        'Your feed is refreshed with new artists and trending tracks.',
    this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      radius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Image.asset(
                iconPath,
                width: 26,
                height: 26,
                color: AureColors.ink,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AureColors.ink,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ),
              if (onClose != null)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onClose,
                  child: const Icon(
                    Icons.close,
                    color: AureColors.muted,
                    size: 20,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: const TextStyle(color: AureColors.inkSoft, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

/// Footer tagline (replaces the old promotional "Make it Happen" block).
Widget makeItHappenCard() {
  return const Padding(
    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'AURÉ',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w300,
              letterSpacing: 8,
              color: AureColors.ink,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'MUSIC WITHOUT LIMITS',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              letterSpacing: 3,
              color: AureColors.muted,
            ),
          ),
        ],
      ),
    ),
  );
}
