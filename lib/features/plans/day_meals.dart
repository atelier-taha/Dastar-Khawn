import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/catalog.dart';
import '../../data/models.dart';

/// One day's breakfast and dinner, used wherever a plan is listed.
class DayMeals extends StatelessWidget {
  const DayMeals({required this.day, required this.plan, super.key});

  final String day;
  final DayPlan plan;

  @override
  Widget build(BuildContext context) {
    Widget meal(IconData icon, String label, String? id) {
      final item = menuItem(id);
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: MergeSemantics(
          child: Row(
            children: [
              Icon(icon, size: 16, semanticLabel: label),
              const SizedBox(width: 8),
              Expanded(child: Text(item?.name ?? 'Not selected')),
              if (item != null)
                Text('${item.calories} cal', style: context.text.bodySmall),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 44,
            child: Text(
              day,
              style: context.text.titleSmall
                  ?.copyWith(color: context.colors.primary),
            ),
          ),
          Expanded(
            child: Column(
              children: [
                meal(Icons.wb_sunny_outlined, 'Breakfast', plan.breakfastId),
                meal(Icons.nights_stay_outlined, 'Dinner', plan.dinnerId),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
