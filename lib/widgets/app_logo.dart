import 'package:flutter/material.dart';

/// AppLogo renders a simple logo/icon. Replace with an Image.asset if you add a brand image.
class AppLogo extends StatelessWidget {
  final double size;
  final String title;
  final bool showTitle;

  const AppLogo({
    super.key,
    this.size = 64,
    this.title = 'Dastar Khawn',
    this.showTitle = true,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFF59E0B), Color(0xFFFBBF24)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.amber.withValues(alpha: 0.25),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Icon(Icons.restaurant_menu, color: const Color(0xFF1E293B), size: size * 0.6),
        ),
        if (showTitle) ...[
          const SizedBox(width: 12),
          Text(
            title,
            style: TextStyle(
              fontSize: size * 0.35,
              fontWeight: FontWeight.w700,
              color: scheme.onSurface,
            ),
          ),
        ],
      ],
    );
  }
}