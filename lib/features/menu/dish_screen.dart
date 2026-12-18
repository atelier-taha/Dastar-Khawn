import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/catalog.dart';

class DishScreen extends StatelessWidget {
  const DishScreen({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context) {
    final dish = menuItem(id);
    if (dish == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.restaurant,
          title: 'Dish not found',
          message: 'This dish is no longer available.',
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(dish.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          PageBody(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Hero(
                    tag: 'dish-${dish.id}',
                    child: FoodImage(
                      url: dish.imageUrl,
                      label: dish.name,
                      height: 240,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(dish.name, style: context.text.headlineSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      pkr(dish.priceRs),
                      style: context.text.titleLarge
                          ?.copyWith(color: context.brand.success),
                    ),
                    Text('${dish.calories} cal'),
                    VegBadge(veg: dish.veg),
                  ],
                ),
                const SizedBox(height: 16),
                const Text('Prepared fresh every day for hostel students.'),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () => context.push(Routes.editPlan()),
                  icon: const Icon(Icons.calendar_month),
                  label: const Text('Plan My Week'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
