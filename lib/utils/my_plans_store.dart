import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Days used in a weekly plan (Mon..Sun).
const kWeekDays = <String>['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// Finds the Monday start of the given date (00:00 local time).
DateTime mondayStartOf(DateTime d) {
  final monday = d.subtract(Duration(days: (d.weekday - DateTime.monday)));
  return DateTime(monday.year, monday.month, monday.day);
}

/// Finds the Monday start of the current week.
DateTime currentWeekStart() => mondayStartOf(DateTime.now());

class DayPlan {
  final String? breakfastId; // id of MenuItem in breakfast catalog
  final String? dinnerId;    // id of MenuItem in dinner catalog

  const DayPlan({this.breakfastId, this.dinnerId});

  DayPlan copyWith({String? breakfastId, String? dinnerId}) =>
      DayPlan(breakfastId: breakfastId ?? this.breakfastId, dinnerId: dinnerId ?? this.dinnerId);

  Map<String, dynamic> toMap() => {'breakfastId': breakfastId, 'dinnerId': dinnerId};

  factory DayPlan.fromMap(Map<String, dynamic>? map) {
    if (map == null) return const DayPlan();
    return DayPlan(
      breakfastId: map['breakfastId'] as String?,
      dinnerId: map['dinnerId'] as String?,
    );
  }
}

class CustomWeeklyPlan {
  final DateTime weekStart; // Monday
  final Map<String, DayPlan> days; // Mon..Sun

  /// NEW: One time for the whole week
  /// Store 24-hour hour integers:
  /// - breakfastHour: 7..11 (AM)
  /// - dinnerHour: 18..22 (PM -> 6..10)
  final int? breakfastHour;
  final int? dinnerHour;

  const CustomWeeklyPlan({
    required this.weekStart,
    required this.days,
    this.breakfastHour,
    this.dinnerHour,
  });

  Map<String, dynamic> toMap() => {
        'weekStart': weekStart.millisecondsSinceEpoch,
        'days': days.map((k, v) => MapEntry(k, v.toMap())),
        'breakfastHour': breakfastHour,
        'dinnerHour': dinnerHour,
      };

  factory CustomWeeklyPlan.fromMap(Map<String, dynamic> map) {
    final ws = DateTime.fromMillisecondsSinceEpoch((map['weekStart'] ?? 0) as int);
    final rawDays = (map['days'] ?? {}) as Map<String, dynamic>;
    final parsed = <String, DayPlan>{};
    for (final d in kWeekDays) {
      parsed[d] = DayPlan.fromMap(rawDays[d] as Map<String, dynamic>?);
    }
    // Backward-compatible: hours may be absent
    final bh = (map['breakfastHour'] is int) ? map['breakfastHour'] as int : null;
    final dh = (map['dinnerHour'] is int) ? map['dinnerHour'] as int : null;

    return CustomWeeklyPlan(
      weekStart: mondayStartOf(ws),
      days: parsed,
      breakfastHour: bh,
      dinnerHour: dh,
    );
  }
}

/// Local persistence (demo) via SharedPreferences.
/// We store plans under keys with a common prefix so we can list them.
class MyPlansStore {
  static const _prefix = 'custom_weekly_plan_';
  static String _keyFor(DateTime weekStart) =>
      '$_prefix${mondayStartOf(weekStart).millisecondsSinceEpoch}';

  /// Load a plan for [weekStart] (Monday).
  static Future<CustomWeeklyPlan?> load(DateTime weekStart) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyFor(weekStart));
    if (raw == null) return null;
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return CustomWeeklyPlan.fromMap(map);
  }

  /// Save plan for [plan.weekStart].
  static Future<void> save(CustomWeeklyPlan plan) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyFor(plan.weekStart), jsonEncode(plan.toMap()));
  }

  static Future<void> delete(DateTime weekStart) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyFor(weekStart));
  }

  static Future<CustomWeeklyPlan?> loadCurrentWeek() => load(currentWeekStart());

  static Future<void> saveCurrentWeek(Map<String, DayPlan> days,
      {int? breakfastHour, int? dinnerHour}) =>
      save(CustomWeeklyPlan(
        weekStart: currentWeekStart(),
        days: days,
        breakfastHour: breakfastHour,
        dinnerHour: dinnerHour,
      ));

  /// List all saved plans (sorted by weekStart ascending).
  static Future<List<CustomWeeklyPlan>> loadAllSorted() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys().where((k) => k.startsWith(_prefix)).toList();
    final plans = <CustomWeeklyPlan>[];
    for (final k in keys) {
      final raw = prefs.getString(k);
      if (raw == null) continue;
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        plans.add(CustomWeeklyPlan.fromMap(map));
      } catch (_) {
        // ignore malformed entries
      }
    }
    plans.sort((a, b) => a.weekStart.compareTo(b.weekStart));
    return plans;
  }
}