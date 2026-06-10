import 'package:intl/intl.dart';

/// Date helpers for week calculations and formatting.
class DH {
  /// Returns the start of week (midnight) for [date].
  /// [weekStart] is one of DateTime.monday..sunday.
  static DateTime startOfWeek(DateTime date, {int weekStart = DateTime.monday}) {
    final d = DateTime(date.year, date.month, date.day);
    final diff = (d.weekday - weekStart) % 7;
    return d.subtract(Duration(days: diff));
  }

  /// Returns the end of week (23:59:59.999) for [date].
  static DateTime endOfWeek(DateTime date, {int weekStart = DateTime.monday}) {
    final start = startOfWeek(date, weekStart: weekStart);
    final end = start.add(const Duration(days: 7)).subtract(const Duration(milliseconds: 1));
    return end;
  }

  /// ISO-8601 week number (1..53)
  static int isoWeekNumber(DateTime date) {
    // ISO week: Thursday-based week calculation
    final thursday = date.add(Duration(days: 4 - (date.weekday == 7 ? 7 : date.weekday)));
    final firstThursday = DateTime(thursday.year, 1, 4);
    final weekNumber = ((thursday.millisecondsSinceEpoch - firstThursday.millisecondsSinceEpoch) /
                Duration.millisecondsPerDay)
            .floor() ~/
        7 +
        1;
    return weekNumber;
  }

  /// Formats a date to 'Mon, 1 Jan' style.
  static String formatShort(DateTime date) => DateFormat('EEE, d MMM').format(date);

  /// Returns day short label: Mon/Tue/Wed...
  static String dayShort(DateTime date) => DateFormat('EEE').format(date);

  /// Next Monday (or next [weekStart]) from [date].
  static DateTime nextWeekStart(DateTime date, {int weekStart = DateTime.monday}) {
    final start = startOfWeek(date, weekStart: weekStart);
    return start.add(const Duration(days: 7));
  }
}