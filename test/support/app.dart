import 'package:dastar_khaw_1/app/app.dart';
import 'package:dastar_khaw_1/data/models.dart';
import 'package:dastar_khaw_1/data/providers.dart';
import 'package:dastar_khaw_1/data/repositories.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sembast/sembast_memory.dart';

/// Pumps the whole app on an in-memory database at [size].
Future<Database> pumpApp(
  WidgetTester tester, {
  bool entered = true,
  String themeMode = 'light',
  Size size = const Size(390, 844),
  bool withPlan = false,
  int hour = 6,
}) async {
  // Monday 8 Dec 2025.
  final now = DateTime(2025, 12, 8, hour);
  disableSembastCooperator();
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final db = (await tester.runAsync(() async {
    final db = await newDatabaseFactoryMemory().openDatabase('widget.db');
    await SettingsRepository(db).setThemeMode(themeMode);
    if (withPlan) {
      // Confirmed at 06:00, so Monday breakfast is delivered by 09:00.
      await PlanRepository(db, clock: () => DateTime(2025, 12, 8, 6)).commit(
        WeeklyPlan(
          weekStart: mondayOf(now),
          days: {
            for (final d in weekDays)
              d: const DayPlan(
                breakfastId: 'bf_alo_bun',
                dinnerId: 'dn_daal_chawal',
              ),
            'Mon': const DayPlan(breakfastId: 'bf_alo_bun'),
          },
          breakfastHour: 8,
          dinnerHour: 20,
        ),
      );
    }
    return db;
  }))!;

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        initiallyEnteredProvider.overrideWithValue(entered),
        clockProvider.overrideWithValue(() => now),
      ],
      child: const DastarKhawnApp(),
    ),
  );
  await settle(tester);
  return db;
}

/// Lets database streams deliver, then finishes animations. Skeletons animate
/// forever, so plain pumpAndSettle would time out while data is loading.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.pumpAndSettle();
}
