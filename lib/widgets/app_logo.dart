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
            color: scheme.primary.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: scheme.primary),
          ),
          child: Icon(Icons.restaurant_menu, color: scheme.primary, size: size * 0.6),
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