import 'package:flutter/material.dart';
import '../menu/catalog.dart';
import '../../theme/colors.dart';
import '../../utils/formatters.dart';
import '../../utils/my_plans_store.dart';
import '../../utils/wallet_orders_store.dart';
import 'custom_weekly_plan_screen.dart';
import 'weekly_types.dart';

class WeeklyPlanOptionScreen extends StatelessWidget {
  static const routeName = '/weekly-plan';
  final WeeklyPlanType? type;

  const WeeklyPlanOptionScreen({super.key, this.type});

  String _title(WeeklyPlanType t) {
    switch (t) {
      case WeeklyPlanType.premium:
        return 'Premium Weekly Plan';
      case WeeklyPlanType.value:
        return 'Value Weekly Plan';
      case WeeklyPlanType.saving:
        return 'Saving Weekly Plan';
      case WeeklyPlanType.custom:
        return 'Custom Weekly Plan';
    }
  }

  int _price(WeeklyPlanType t) {
    switch (t) {
      case WeeklyPlanType.premium:
        return 3500;
      case WeeklyPlanType.value:
        return 2800;
      case WeeklyPlanType.saving:
        return 2200;
      case WeeklyPlanType.custom:
        return 0;
    }
  }

  String _tagline(WeeklyPlanType t) {
    switch (t) {
      case WeeklyPlanType.premium:
        return 'Chef specials • Highest quality meals • Premium nutrition';
      case WeeklyPlanType.value:
        return 'Best balance of taste, hearty portions, and student budget';
      case WeeklyPlanType.saving:
        return 'Budget-friendly daily comfort food for hostel life';
      case WeeklyPlanType.custom:
        return 'Choose your own breakfast and dinner for each day';
    }
  }

  Map<String, DayPlan> _presetSchedule(WeeklyPlanType t) {
    switch (t) {
      case WeeklyPlanType.premium:
        return const {
          'Mon': DayPlan(breakfastId: 'bf_paneer_paratha', dinnerId: 'dn_chicken_pulao'),
          'Tue': DayPlan(breakfastId: 'bf_anda_omelette', dinnerId: 'dn_paneer_tikka'),
          'Wed': DayPlan(breakfastId: 'bf_chana_puri', dinnerId: 'dn_anda_kofta'),
          'Thu': DayPlan(breakfastId: 'bf_suji_halwa_puri', dinnerId: 'dn_chicken_pulao'),
          'Fri': DayPlan(breakfastId: 'bf_chicken_sandwich', dinnerId: 'dn_paneer_tikka'),
          'Sat': DayPlan(breakfastId: 'bf_paneer_paratha', dinnerId: 'dn_anda_kofta'),
          'Sun': DayPlan(breakfastId: 'bf_chana_puri', dinnerId: 'dn_chicken_pulao'),
        };
      case WeeklyPlanType.value:
        return const {
          'Mon': DayPlan(breakfastId: 'bf_anda_omelette', dinnerId: 'dn_daal_chawal'),
          'Tue': DayPlan(breakfastId: 'bf_alo_bun', dinnerId: 'dn_aloo_keema'),
          'Wed': DayPlan(breakfastId: 'bf_paneer_paratha', dinnerId: 'dn_chana_masala'),
          'Thu': DayPlan(breakfastId: 'bf_anda_omelette', dinnerId: 'dn_daal_chawal'),
          'Fri': DayPlan(breakfastId: 'bf_chana_puri', dinnerId: 'dn_aloo_keema'),
          'Sat': DayPlan(breakfastId: 'bf_alo_bun', dinnerId: 'dn_daal_chawal'),
          'Sun': DayPlan(breakfastId: 'bf_anda_omelette', dinnerId: 'dn_chana_masala'),
        };
      case WeeklyPlanType.saving:
      case WeeklyPlanType.custom:
        return const {
          'Mon': DayPlan(breakfastId: 'bf_alo_bun', dinnerId: 'dn_daal_chawal'),
          'Tue': DayPlan(breakfastId: 'bf_anda_omelette', dinnerId: 'dn_chana_masala'),
          'Wed': DayPlan(breakfastId: 'bf_alo_bun', dinnerId: 'dn_daal_chawal'),
          'Thu': DayPlan(breakfastId: 'bf_anda_omelette', dinnerId: 'dn_daal_chawal'),
          'Fri': DayPlan(breakfastId: 'bf_alo_bun', dinnerId: 'dn_chana_masala'),
          'Sat': DayPlan(breakfastId: 'bf_anda_omelette', dinnerId: 'dn_daal_chawal'),
          'Sun': DayPlan(breakfastId: 'bf_alo_bun', dinnerId: 'dn_chana_masala'),
        };
    }
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final planType = type ?? (args is WeeklyPlanArgs ? args.type : WeeklyPlanType.value);
    final scheme = Theme.of(context).colorScheme;

    if (planType == WeeklyPlanType.custom) {
      return const CustomWeeklyPlanScreen();
    }

    final price = _price(planType);
    final schedule = _presetSchedule(planType);

    return Scaffold(
      appBar: AppBar(title: Text(_title(planType))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Plan Hero Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _title(planType),
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '7 Days',
                          style: TextStyle(
                            color: scheme.onPrimaryContainer,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(_tagline(planType), style: TextStyle(color: scheme.onSurfaceVariant)),
                  const SizedBox(height: 12),
                  Text(
                    '${FM.pkr(price)} / week',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.success,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text('Includes 14 meals (7 Breakfasts + 7 Dinners)'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Daily Meals Breakdown
          const Text(
            'Included Weekly Menu',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),

          ...kWeekDays.map((day) {
            final dp = schedule[day] ?? const DayPlan();
            final bf = Catalog.byId(dp.breakfastId);
            final dn = Catalog.byId(dp.dinnerId);

            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      day,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: scheme.primary,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.wb_sunny_outlined, size: 16, color: Colors.amber),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            bf != null ? 'Breakfast: ${bf.name}' : 'Breakfast: Default',
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.nights_stay_outlined, size: 16, color: Colors.indigo),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            dn != null ? 'Dinner: ${dn.name}' : 'Dinner: Default',
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),

          const SizedBox(height: 16),

          // Subscribe Button
          FilledButton.icon(
            onPressed: () async {
              await WalletOrdersStore.applyPlanReservation(amountRs: price, mealsCount: 14);
              await MyPlansStore.saveCurrentWeek(
                schedule,
                breakfastHour: 8,
                dinnerHour: 20,
              );
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Subscribed to ${_title(planType)}!')),
              );
              Navigator.pop(context);
            },
            icon: const Icon(Icons.check_circle_outline),
            label: Text('Subscribe Now (${FM.pkr(price)})'),
          ),

          const SizedBox(height: 8),

          OutlinedButton.icon(
            onPressed: () {
              Navigator.of(context).pushReplacementNamed(CustomWeeklyPlanScreen.routeName);
            },
            icon: const Icon(Icons.tune),
            label: const Text('Customize Meals for This Week'),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}