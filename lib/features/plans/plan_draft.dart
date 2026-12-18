import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models.dart';
import '../../data/providers.dart';

/// The unsaved plan being edited for one week.
class PlanDraft extends Notifier<WeeklyPlan> {
  PlanDraft(this.week);

  final DateTime week;

  @override
  WeeklyPlan build() {
    // The editor only creates this once saved plans have loaded.
    final saved = ref
        .read(plansProvider)
        .value
        ?.where((p) => p.weekStart == week)
        .firstOrNull;
    return saved ??
        WeeklyPlan(
          weekStart: week,
          days: const {},
          breakfastHour: 8,
          dinnerHour: 20,
        );
  }

  void setDay(String day, DayPlan meals) =>
      _update(days: {...state.days, day: meals});

  void setBreakfastHour(int hour) => _update(breakfastHour: hour);

  void setDinnerHour(int hour) => _update(dinnerHour: hour);

  void _update({
    Map<String, DayPlan>? days,
    int? breakfastHour,
    int? dinnerHour,
  }) {
    state = WeeklyPlan(
      weekStart: week,
      days: days ?? state.days,
      breakfastHour: breakfastHour ?? state.breakfastHour,
      dinnerHour: dinnerHour ?? state.dinnerHour,
    );
  }
}

final planDraftProvider =
    NotifierProvider.autoDispose.family<PlanDraft, WeeklyPlan, DateTime>(
  PlanDraft.new,
);
