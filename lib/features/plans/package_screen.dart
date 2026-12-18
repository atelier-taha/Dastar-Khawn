import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/close_page.dart';
import '../../app/router.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/catalog.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../data/repositories.dart';
import 'day_meals.dart';

class PackageScreen extends ConsumerStatefulWidget {
  const PackageScreen({required this.id, super.key});

  final String id;

  @override
  ConsumerState<PackageScreen> createState() => _PackageScreenState();
}

class _PackageScreenState extends ConsumerState<PackageScreen> {
  bool _saving = false;

  WeeklyPlan _planFor(PlanPackage package) => WeeklyPlan(
        weekStart: mondayOf(ref.read(clockProvider)()),
        days: package.days,
        breakfastHour: 8,
        dinnerHour: 20,
      );

  Future<void> _subscribe(PlanPackage package) async {
    setState(() => _saving = true);
    final error = await ref
        .read(planRepositoryProvider)
        .commit(_planFor(package), flatPriceRs: package.priceRs);
    if (!mounted) return;
    setState(() => _saving = false);
    showMessage(context, error ?? 'Subscribed to ${package.title}!');
    if (error != null) return;
    await HapticFeedback.mediumImpact();
    if (mounted) closePage(context);
  }

  @override
  Widget build(BuildContext context) {
    final package = planPackages.where((p) => p.id == widget.id).firstOrNull;
    if (package == null) {
      return Scaffold(
        appBar: AppBar(leading: const PageBackButton()),
        body: const EmptyState(
          icon: Icons.restaurant,
          title: 'Plan not found',
          message: 'This plan is no longer offered.',
        ),
      );
    }
    final upcoming = PlanRepository.upcomingOrders(
      _planFor(package),
      ref.watch(clockProvider)(),
      flatPriceRs: package.priceRs,
    );
    final due = upcoming.fold(0, (sum, o) => sum + o.totalRs);

    return Scaffold(
      appBar: AppBar(
        leading: const PageBackButton(),
        title: Text(package.title),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          PageBody(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(package.tagline),
                const SizedBox(height: 8),
                Text(
                  '${pkr(package.priceRs)} / week',
                  style: context.text.headlineSmall
                      ?.copyWith(color: context.brand.success),
                ),
                Text(
                  upcoming.length == 14
                      ? '14 meals: 7 breakfasts and 7 dinners'
                      : '${meals(upcoming.length)} left this week, '
                          'so you pay ${pkr(due)}',
                ),
                const SectionTitle('Included menu'),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        for (final day in weekDays)
                          DayMeals(day: day, plan: package.days[day]!),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _saving || upcoming.isEmpty
                      ? null
                      : () => _subscribe(package),
                  icon: const Icon(Icons.check_circle_outline),
                  label: Text(
                    upcoming.isEmpty
                        ? 'No meals left this week'
                        : 'Subscribe (${pkr(due)})',
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => context.pushReplacement(Routes.editPlan()),
                  icon: const Icon(Icons.tune),
                  label: const Text('Customize meals instead'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
