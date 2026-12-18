import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../plans/day_meals.dart';

class MyPlans extends ConsumerWidget {
  const MyPlans({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plans = ref.watch(plansProvider).value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(
          'My Scheduled Plans',
          trailing: TextButton.icon(
            onPressed: () => context.push(Routes.editPlan()),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('New Plan'),
          ),
        ),
        if (plans == null)
          const Skeleton(height: 72, radius: 16)
        else if (plans.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'No saved meal plans yet. Tap "New Plan" to build one.',
                style: TextStyle(color: context.colors.onSurfaceVariant),
              ),
            ),
          )
        else
          for (final plan in plans)
            Padding(
              key: ValueKey(plan.weekStart),
              padding: const EdgeInsets.only(bottom: 8),
              child: _PlanTile(plan: plan),
            ),
      ],
    );
  }
}

class _PlanTile extends ConsumerWidget {
  const _PlanTile({required this.plan});

  final WeeklyPlan plan;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final repository = ref.read(planRepositoryProvider);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this plan?'),
        content: const Text(
          'Meals that are not yet delivered will be cancelled and their '
          'money returned to your wallet.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) await repository.delete(plan.weekStart);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final past = plan.weekStart.isBefore(mondayOf(ref.watch(clockProvider)()));
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        shape: const Border(),
        title: Text('Week of ${weekRange(plan.weekStart)}'),
        subtitle: Text(
          'Breakfast ${formatHour(context, plan.breakfastHour)} • '
          'Dinner ${formatHour(context, plan.dinnerHour)}',
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        children: [
          for (final day in weekDays) DayMeals(day: day, plan: plan.day(day)),
          OverflowBar(
            children: [
              if (!past)
                TextButton.icon(
                  onPressed: () =>
                      context.push(Routes.editPlan(plan.weekStart)),
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit'),
                ),
              TextButton.icon(
                onPressed: () => _delete(context, ref),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Delete'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
