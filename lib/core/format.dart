import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/models.dart';

String pkr(int amount) => 'PKR ${NumberFormat('#,##0').format(amount)}';

String meals(int count) => '$count ${count == 1 ? 'meal' : 'meals'}';

String mealName(MealType type) =>
    type == MealType.breakfast ? 'Breakfast' : 'Dinner';

String formatDay(DateTime d) => DateFormat('EEE, d MMM').format(d);

String weekRange(DateTime weekStart) {
  final end = DateTime(weekStart.year, weekStart.month, weekStart.day + 6);
  final f = DateFormat('d MMM');
  return '${f.format(weekStart)} - ${f.format(end)}';
}

String formatHour(BuildContext context, int? hour) => hour == null
    ? 'Not set'
    : MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay(hour: hour, minute: 0));
