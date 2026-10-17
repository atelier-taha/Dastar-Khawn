import 'package:flutter/material.dart';
import '../../models/menu_item.dart';
import '../../theme/colors.dart';

class ItemDetailScreen extends StatelessWidget {
  static const routeName = '/item';
  final String title;
  final String price;
  final String category;
  final String? imageUrl;
  final int? calories;
  final bool veg;
  final String? description;

  const ItemDetailScreen({
    super.key,
    required this.title,
    required this.price,
    required this.category,
    this.imageUrl,
    this.calories,
    this.veg = false,
    this.description,
  });

  factory ItemDetailScreen.fromMenuItem(MenuItem item) {
    return ItemDetailScreen(
      title: item.name,
      price: 'PKR ${(item.priceCents / 100).toStringAsFixed(0)}',
      category: item.category,
      imageUrl: item.imageUrl,
      calories: item.calories,
      veg: item.veg,
      description: 'Fresh and nutritious meal prepared daily for hostel students.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Dish Image
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              height: 220,
              width: double.infinity,
              child: imageUrl != null && imageUrl!.isNotEmpty
                  ? Image.network(
                      imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: scheme.surfaceContainerHighest,
                        child: Icon(Icons.fastfood, size: 72, color: scheme.primary),
                      ),
                    )
                  : Container(
                      color: scheme.surfaceContainerHighest,
                      child: Icon(Icons.fastfood, size: 72, color: scheme.primary),
                    ),
            ),
          ),
          const SizedBox(height: 16),

          // Title & Veg Badge
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: veg ? AppColors.success.withValues(alpha: 0.12) : AppColors.danger.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: veg ? AppColors.success : AppColors.danger),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.circle, size: 8, color: veg ? AppColors.success : AppColors.danger),
                    const SizedBox(width: 4),
                    Text(
                      veg ? 'Veg' : 'Non-Veg',
                      style: TextStyle(
                        color: veg ? AppColors.success : AppColors.danger,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Price & Calories
          Row(
            children: [
              Text(
                price,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.success,
                ),
              ),
              const SizedBox(width: 12),
              Text('•', style: TextStyle(color: scheme.outline)),
              const SizedBox(width: 12),
              Text(
                category.toUpperCase(),
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurfaceVariant,
                  fontSize: 13,
                ),
              ),
              if (calories != null && calories! > 0) ...[
                const SizedBox(width: 12),
                Text('•', style: TextStyle(color: scheme.outline)),
                const SizedBox(width: 12),
                Row(
                  children: [
                    Icon(Icons.local_fire_department, size: 16, color: AppColors.accent),
                    const SizedBox(width: 4),
                    Text('$calories cal', style: TextStyle(color: scheme.onSurfaceVariant)),
                  ],
                ),
              ],
            ],
          ),

          const SizedBox(height: 20),
          const Text(
            'About this dish',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            description ??
                'Prepared fresh with quality ingredients according to daily hostel kitchen guidelines. Balanced nutrition suited for everyday meals.',
            style: TextStyle(color: scheme.onSurfaceVariant, height: 1.4),
          ),

          const SizedBox(height: 32),
          FilledButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('$title is included in available weekly meal plans!')),
              );
            },
            icon: const Icon(Icons.add),
            label: const Text('Add to Weekly Planner'),
          ),
        ],
      ),
    );
  }
}