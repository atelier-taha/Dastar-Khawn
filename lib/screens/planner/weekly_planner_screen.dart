import 'package:flutter/material.dart';
import '../menu/catalog.dart';
import '../plans/custom_weekly_plan_screen.dart';
import '../../utils/my_plans_store.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/loading_indicator.dart';

class WeeklyPlannerScreen extends StatefulWidget {
  static const routeName = '/planner';
  const WeeklyPlannerScreen({super.key});

  @override
  State<WeeklyPlannerScreen> createState() => _WeeklyPlannerScreenState();
}

class _WeeklyPlannerScreenState extends State<WeeklyPlannerScreen> {
  bool _loading = true;
  CustomWeeklyPlan? _currentPlan;

  @override
  void initState() {
    super.initState();
    _loadPlan();
  }

  Future<void> _loadPlan() async {
    setState(() => _loading = true);
    final plan = await MyPlansStore.loadCurrentWeek();
    if (!mounted) return;
    setState(() {
      _currentPlan = plan;
      _loading = false;
    });
  }

  String _formatHour(int? h) {
    if (h == null) return 'Not set';
    final t = TimeOfDay(hour: h, minute: 0);
    return MaterialLocalizations.of(context).formatTimeOfDay(t, alwaysUse24HourFormat: false);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Weekly Schedule'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: _loadPlan,
          ),
          if (_currentPlan != null)
            IconButton(
              icon: const Icon(Icons.edit),
              tooltip: 'Edit Plan',
              onPressed: () async {
                await Navigator.of(context).pushNamed(CustomWeeklyPlanScreen.routeName);
                _loadPlan();
              },
            ),
        ],
      ),
      body: _loading
          ? const LoadingIndicator(label: 'Loading schedule...')
          : _currentPlan == null
              ? EmptyState(
                  icon: Icons.calendar_month,
                  title: 'No Active Meal Plan',
                  message:
                      'You do not have a meal plan scheduled for this week. Build your custom plan or choose a weekly package to start receiving meals!',
                  actionLabel: 'Create Weekly Plan',
                  onAction: () async {
                    await Navigator.of(context).pushNamed(CustomWeeklyPlanScreen.routeName);
                    _loadPlan();
                  },
                )
              : RefreshIndicator(
                  onRefresh: _loadPlan,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      // Timing Card
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(Icons.wb_sunny_outlined, size: 18, color: Colors.amber),
                                        const SizedBox(width: 6),
                                        Text('Breakfast: ${_formatHour(_currentPlan?.breakfastHour)}',
                                            style: const TextStyle(fontWeight: FontWeight.w600)),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        const Icon(Icons.nights_stay_outlined, size: 18, color: Colors.indigo),
                                        const SizedBox(width: 6),
                                        Text('Dinner: ${_formatHour(_currentPlan?.dinnerHour)}',
                                            style: const TextStyle(fontWeight: FontWeight.w600)),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              OutlinedButton.icon(
                                onPressed: () async {
                                  await Navigator.of(context).pushNamed(CustomWeeklyPlanScreen.routeName);
                                  _loadPlan();
                                },
                                icon: const Icon(Icons.edit, size: 16),
                                label: const Text('Edit'),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Days
                      ...kWeekDays.map((d) {
                        final dp = _currentPlan?.days[d] ?? const DayPlan();
                        final bf = Catalog.byId(dp.breakfastId);
                        final dn = Catalog.byId(dp.dinnerId);

                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  d,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: scheme.primary,
                                  ),
                                ),
                                const Divider(height: 16),
                                Row(
                                  children: [
                                    const Icon(Icons.wb_sunny, size: 16, color: Colors.amber),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        bf != null ? bf.name : 'No breakfast selected',
                                        style: TextStyle(
                                          fontWeight: bf != null ? FontWeight.w600 : FontWeight.normal,
                                          color: bf != null ? scheme.onSurface : scheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                    if (bf != null)
                                      Text('${bf.calories} cal',
                                          style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Icon(Icons.nights_stay, size: 16, color: Colors.indigo),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        dn != null ? dn.name : 'No dinner selected',
                                        style: TextStyle(
                                          fontWeight: dn != null ? FontWeight.w600 : FontWeight.normal,
                                          color: dn != null ? scheme.onSurface : scheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                    if (dn != null)
                                      Text('${dn.calories} cal',
                                          style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
    );
  }
}