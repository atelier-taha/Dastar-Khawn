import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/close_page.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/catalog.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../data/repositories.dart';
import 'plan_draft.dart';

class PlanEditorScreen extends ConsumerStatefulWidget {
  const PlanEditorScreen({this.week, super.key});

  /// Any date in the week to edit. Defaults to the current week.
  final DateTime? week;

  @override
  ConsumerState<PlanEditorScreen> createState() => _PlanEditorScreenState();
}

class _PlanEditorScreenState extends ConsumerState<PlanEditorScreen> {
  late final DateTime _thisWeek = mondayOf(ref.read(clockProvider)());
  late DateTime _week = _clamp(widget.week ?? _thisWeek);
  bool _saving = false;

  DateTime _clamp(DateTime date) {
    final monday = mondayOf(date);
    return monday.isBefore(_thisWeek) ? _thisWeek : monday;
  }

  Future<void> _pickWeek() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _week,
      firstDate: _thisWeek,
      lastDate: DateTime(_thisWeek.year + 1, _thisWeek.month, _thisWeek.day),
    );
    if (picked != null) setState(() => _week = _clamp(picked));
  }

  /// Summary of the meals that are still ahead, which is what gets charged.
  String _quote(WeeklyPlan plan) {
    final orders =
        PlanRepository.upcomingOrders(plan, ref.read(clockProvider)());
    final total = orders.fold(0, (sum, o) => sum + o.totalRs);
    return '${meals(orders.length)} • ${pkr(total)}';
  }

  Future<void> _save(WeeklyPlan plan) async {
    setState(() => _saving = true);
    final charged = _quote(plan);
    final error = await ref.read(planRepositoryProvider).commit(plan);
    if (!mounted) return;
    setState(() => _saving = false);
    if (error != null) {
      showMessage(context, error);
      return;
    }
    await HapticFeedback.mediumImpact();
    if (!mounted) return;
    showMessage(
      context,
      'Plan confirmed: $charged',
    );
    closePage(context);
  }

  @override
  Widget build(BuildContext context) {
    final loaded = ref.watch(plansProvider).hasValue;
    return Scaffold(
      appBar: AppBar(
        leading: const PageBackButton(),
        title: const Text('Custom Weekly Plan'),
      ),
      body: SafeArea(child: loaded ? _form(context) : const SkeletonList()),
    );
  }

  Widget _form(BuildContext context) {
    final plan = ref.watch(planDraftProvider(_week));
    final draft = ref.read(planDraftProvider(_week).notifier);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        PageBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  leading: const Icon(Icons.calendar_month),
                  title: Text('Week of ${weekRange(_week)}'),
                  subtitle: const Text('Tap to choose another week'),
                  onTap: _pickWeek,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _Choice<int>(
                      label: 'Breakfast time',
                      value: plan.breakfastHour,
                      options: {
                        for (final h in [7, 8, 9, 10, 11])
                          h: formatHour(context, h),
                      },
                      onChanged: (h) => draft.setBreakfastHour(h!),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _Choice<int>(
                      label: 'Dinner time',
                      value: plan.dinnerHour,
                      options: {
                        for (final h in [18, 19, 20, 21, 22])
                          h: formatHour(context, h),
                      },
                      onChanged: (h) => draft.setDinnerHour(h!),
                    ),
                  ),
                ],
              ),
              for (final day in weekDays) ...[
                const SizedBox(height: 12),
                _DayEditor(
                  day: day,
                  meals: plan.day(day),
                  onChanged: (meals) => draft.setDay(day, meals),
                ),
              ],
              const SizedBox(height: 16),
              Text(
                _quote(plan),
                textAlign: TextAlign.center,
                style: context.text.titleMedium,
              ),
              Text(
                'Meals whose delivery time has passed are not charged.',
                textAlign: TextAlign.center,
                style: context.text.bodySmall,
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: _saving ? null : () => _save(plan),
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Confirm Plan'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DayEditor extends StatelessWidget {
  const _DayEditor({
    required this.day,
    required this.meals,
    required this.onChanged,
  });

  final String day;
  final DayPlan meals;
  final ValueChanged<DayPlan> onChanged;

  Map<String?, String> _options(List<MenuItem> items) => {
        null: 'None',
        for (final i in items) i.id: '${i.name} (${pkr(i.priceRs)})',
      };

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(child: Text(day, style: context.text.titleMedium)),
                  IconButton(
                    tooltip: 'Clear $day',
                    icon: const Icon(Icons.clear),
                    onPressed:
                        meals.isEmpty ? null : () => onChanged(const DayPlan()),
                  ),
                ],
              ),
              _Choice<String?>(
                label: 'Breakfast',
                value: meals.breakfastId,
                options: _options(breakfastMenu),
                onChanged: (id) => onChanged(
                  DayPlan(breakfastId: id, dinnerId: meals.dinnerId),
                ),
              ),
              const SizedBox(height: 8),
              _Choice<String?>(
                label: 'Dinner',
                value: meals.dinnerId,
                options: _options(dinnerMenu),
                onChanged: (id) => onChanged(
                  DayPlan(breakfastId: meals.breakfastId, dinnerId: id),
                ),
              ),
            ],
          ),
        ),
      );
}

/// Dropdown that always shows the value it is given.
class _Choice<T> extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final T? value;
  final Map<T, String> options;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) => InputDecorator(
        decoration: InputDecoration(labelText: label),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<T>(
            value: value,
            isExpanded: true,
            isDense: false,
            onChanged: onChanged,
            items: [
              for (final entry in options.entries)
                DropdownMenuItem(
                  value: entry.key,
                  child: Text(entry.value, overflow: TextOverflow.ellipsis),
                ),
            ],
          ),
        ),
      );
}
