import 'package:flutter/material.dart';
import '../../../theme/colors.dart';
import '../../../utils/formatters.dart';
import '../../../utils/my_plans_store.dart';
import '../../menu/catalog.dart';
import '../../plans/custom_weekly_plan_screen.dart';

class MyPlansSection extends StatefulWidget {
  const MyPlansSection({super.key});

  @override
  State<MyPlansSection> createState() => _MyPlansSectionState();
}

class _MyPlansSectionState extends State<MyPlansSection> {
  late Future<List<CustomWeeklyPlan>> _loader;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    setState(() {
      _loader = MyPlansStore.loadAllSorted();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<CustomWeeklyPlan>>(
      future: _loader,
      builder: (context, snap) {
        final plans = snap.data ?? const <CustomWeeklyPlan>[];

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'My Scheduled Plans',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () async {
                        await Navigator.of(context).pushNamed(CustomWeeklyPlanScreen.routeName);
                        _refresh();
                      },
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('New Plan'),
                    ),
                  ],
                ),
                if (snap.connectionState == ConnectionState.waiting)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: LinearProgressIndicator(),
                  )
                else if (plans.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Text(
                      'No saved meal plans yet. Tap "New Plan" to build your custom schedule.',
                      style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                    ),
                  )
                else
                  Column(
                    children: [
                      for (int i = 0; i < plans.length; i++)
                        _PlanCardTile(
                          index: i,
                          plan: plans[i],
                          onChanged: _refresh,
                        ),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PlanCardTile extends StatefulWidget {
  final int index;
  final CustomWeeklyPlan plan;
  final VoidCallback onChanged;

  const _PlanCardTile({
    required this.index,
    required this.plan,
    required this.onChanged,
  });

  @override
  State<_PlanCardTile> createState() => _PlanCardTileState();
}

class _PlanCardTileState extends State<_PlanCardTile> {
  bool _expanded = false;

  String _fmtHour(int? h) {
    if (h == null) return '—';
    return MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay(hour: h, minute: 0),
      alwaysUse24HourFormat: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final fmt = MaterialLocalizations.of(context);
    final ws = widget.plan.weekStart;
    final we = ws.add(const Duration(days: 6));
    final title = 'Week of ${fmt.formatShortDate(ws)} - ${fmt.formatShortDate(we)}';

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        children: [
          ListTile(
            title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(
              'Breakfast: ${_fmtHour(widget.plan.breakfastHour)} • Dinner: ${_fmtHour(widget.plan.dinnerHour)}',
              style: const TextStyle(fontSize: 12),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Edit',
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  onPressed: () async {
                    await Navigator.of(context).pushNamed(CustomWeeklyPlanScreen.routeName);
                    widget.onChanged();
                  },
                ),
                IconButton(
                  tooltip: 'Delete',
                  icon: const Icon(Icons.delete_outline, size: 20),
                  onPressed: () async {
                    await MyPlansStore.delete(ws);
                    widget.onChanged();
                  },
                ),
                Icon(_expanded ? Icons.expand_less : Icons.expand_more),
              ],
            ),
            onTap: () => setState(() => _expanded = !_expanded),
          ),
          if (_expanded) const Divider(height: 1),
          if (_expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
              child: Column(
                children: [
                  for (final d in kWeekDays)
                    _dayRow(d, widget.plan.days[d] ?? const DayPlan(), Theme.of(context).colorScheme),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _dayRow(String d, DayPlan dp, ColorScheme scheme) {
    final b = Catalog.byId(dp.breakfastId);
    final dn = Catalog.byId(dp.dinnerId);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 36,
            child: Text(d, style: TextStyle(fontWeight: FontWeight.w700, color: scheme.primary)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              children: [
                _miniTile('Breakfast', b, scheme),
                const SizedBox(height: 4),
                _miniTile('Dinner', dn, scheme),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniTile(String label, MenuItem? item, ColorScheme scheme) {
    final title = item?.name ?? 'Not selected';
    final sub = item == null ? '' : '${FM.pkr(item.priceRs)} • ${item.calories} cal';
    return Row(
      children: [
        SizedBox(
          width: 70,
          child: Text(
            label,
            style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12),
          ),
        ),
        Expanded(
          child: Text(
            title,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              fontWeight: item != null ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
        if (sub.isNotEmpty) ...[
          const SizedBox(width: 6),
          Text(sub, style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 11)),
        ],
        if (item != null) ...[
          const SizedBox(width: 6),
          Icon(Icons.circle, size: 8, color: item.veg ? AppColors.success : AppColors.danger),
        ],
      ],
    );
  }
}
