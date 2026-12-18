import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../core/format.dart';
import '../../core/widgets.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../plans/day_meals.dart';

class ScheduleScreen extends ConsumerWidget {
  const ScheduleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plans = ref.watch(plansProvider).value;
    final week = mondayOf(ref.watch(clockProvider)());
    final plan = plans?.where((p) => p.weekStart == week).firstOrNull;

    return Scaffold(
      appBar: AppBar(
        title: const Text('This Week'),
        actions: [
          if (plan != null)
            IconButton(
              tooltip: 'Edit plan',
              icon: const Icon(Icons.edit),
              onPressed: () => context.push(Routes.editPlan(week)),
            ),
        ],
      ),
      body: plans == null
          ? const SkeletonList()
          : plan == null
              ? EmptyState(
                  icon: Icons.calendar_month,
                  title: 'No meal plan yet',
                  message: 'Build a plan or choose a package for this week.',
                  actionLabel: 'Create Weekly Plan',
                  onAction: () => context.push(Routes.editPlan()),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    PageBody(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Card(
                            child: ListTile(
                              leading: const Icon(Icons.schedule),
                              title: Text(weekRange(week)),
                              subtitle: Text(
                                'Breakfast '
                                '${formatHour(context, plan.breakfastHour)}'
                                ' • Dinner '
                                '${formatHour(context, plan.dinnerHour)}',
                              ),
                            ),
                          ),
                          for (final day in weekDays) ...[
                            const SizedBox(height: 8),
                            Card(
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: DayMeals(day: day, plan: plan.day(day)),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }
}
