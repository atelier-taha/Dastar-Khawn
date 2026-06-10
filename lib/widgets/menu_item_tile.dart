import 'package:flutter/material.dart';
import '../utils/formatters.dart';

/// A reusable tile for menu items.
/// Provide a network image URL if available; falls back to an icon.
class MenuItemTile extends StatelessWidget {
  final String title;
  final int priceCents;
  final String? subtitle; // e.g. "Mon • Wed • Fri • Rice"
  final String? imageUrl;
  final VoidCallback? onTap;
  final VoidCallback? onAdd;

  const MenuItemTile({
    super.key,
    required this.title,
    required this.priceCents,
    this.subtitle,
    this.imageUrl,
    this.onTap,
    this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final leading = imageUrl != null && imageUrl!.isNotEmpty
        ? ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(imageUrl!, width: 56, height: 56, fit: BoxFit.cover),
          )
        : const Icon(Icons.fastfood, size: 32);

    return Card(
      child: ListTile(
        leading: leading,
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          [
            FM.pkr(priceCents / 100),
            if (subtitle != null && subtitle!.isNotEmpty) subtitle!,
          ].join(' • '),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (onAdd != null)
              IconButton(
                tooltip: 'Add to Planner',
                icon: const Icon(Icons.add),
                onPressed: onAdd,
              ),
            const Icon(Icons.chevron_right),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}