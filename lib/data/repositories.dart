import 'package:sembast/sembast.dart';

import 'catalog.dart';
import 'models.dart';

final _plans = intMapStoreFactory.store('plans'); // key: weekStart millis
final _orders = stringMapStoreFactory.store('orders');
final _settings = StoreRef<String, Object>('settings');

/// Plans, the orders generated from them and the wallet funds. Every change
/// runs in a single transaction, so these three can never disagree.
class PlanRepository {
  PlanRepository(this._db, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final Database _db;
  final DateTime Function() _clock;

  static const demoCreditRs = 10000;
  static const maxTopUpRs = 50000;

  Stream<List<WeeklyPlan>> watchPlans() => _plans
      .query(finder: Finder(sortOrders: [SortOrder(Field.key)]))
      .onSnapshots(_db)
      .map((s) => [for (final r in s) WeeklyPlan.fromMap(r.value)]);

  Stream<List<Order>> watchOrders() =>
      _orders.query().onSnapshots(_db).map((s) {
        return [for (final r in s) Order.fromMap(r.value)]
          ..sort((a, b) => a.deliverAt.compareTo(b.deliverAt));
      });

  Stream<int> watchFunds() => _settings
      .record('funds')
      .onSnapshot(_db)
      .map((s) => s?.value as int? ?? demoCreditRs);

  Future<int> _funds(DatabaseClient db) async =>
      await _settings.record('funds').get(db) as int? ?? demoCreditRs;

  Future<List<Order>> _allOrders(DatabaseClient db) async => [
        for (final r in await _orders.find(db)) Order.fromMap(r.value),
      ];

  /// The orders [plan] would create if confirmed at [now]: one per meal whose
  /// delivery time is still ahead. A fixed [flatPriceRs] package is prorated
  /// to the meals that are left; otherwise each meal costs its menu price.
  static List<Order> upcomingOrders(
    WeeklyPlan plan,
    DateTime now, {
    int? flatPriceRs,
  }) {
    final week = mondayOf(plan.weekStart);
    final meals = <(int, MealType, MenuItem, DateTime)>[];
    var planned = 0;
    for (var i = 0; i < weekDays.length; i++) {
      final day = plan.day(weekDays[i]);
      for (final (type, id, hour) in [
        (MealType.breakfast, day.breakfastId, plan.breakfastHour ?? 8),
        (MealType.dinner, day.dinnerId, plan.dinnerHour ?? 20),
      ]) {
        final item = menuItem(id);
        if (item == null) continue;
        planned++;
        final at = DateTime(week.year, week.month, week.day + i, hour);
        if (at.isAfter(now)) meals.add((i, type, item, at));
      }
    }

    final package = flatPriceRs == null || planned == 0
        ? null
        : (flatPriceRs * meals.length / planned).round();
    // Cumulative rounding, so the shares add up to the package total exactly.
    int share(int count) => (package! * count / meals.length).round();

    return [
      for (final (n, (i, type, item, at)) in meals.indexed)
        Order(
          id: '${week.millisecondsSinceEpoch}_${weekDays[i]}_${type.name}',
          weekStart: week,
          type: type,
          itemId: item.id,
          totalRs: package == null ? item.priceRs : share(n + 1) - share(n),
          deliverAt: at,
        ),
    ];
  }

  /// Confirms [plan] for its week. Meals already delivered are kept as they
  /// are; everything still ahead is replaced (releasing its reservation).
  ///
  /// Returns an error message, or null on success.
  Future<String?> commit(WeeklyPlan plan, {int? flatPriceRs}) {
    return _db.transaction((txn) async {
      final now = _clock();
      final week = mondayOf(plan.weekStart);
      if (week.isBefore(mondayOf(now))) return 'Past weeks cannot be planned';

      final all = await _allOrders(txn);
      final existing = all.where((o) => o.weekStart == week).toList();
      final kept = existing.where((o) => o.isDelivered(now)).toList();
      final keptIds = {for (final o in kept) o.id};
      final fresh = [
        for (final o in upcomingOrders(plan, now, flatPriceRs: flatPriceRs))
          if (!keptIds.contains(o.id)) o,
      ];
      if (fresh.isEmpty) {
        return 'Pick at least one meal that is still ahead';
      }

      final wallet = Wallet.from(
        await _funds(txn),
        [...all.where((o) => o.weekStart != week), ...kept, ...fresh],
        now,
      );
      if (wallet.availableRs < 0) {
        return 'Not enough balance. Top up at least PKR ${-wallet.availableRs} more.';
      }

      for (final o in existing.where((o) => !o.isDelivered(now))) {
        await _orders.record(o.id).delete(txn);
      }
      for (final o in fresh) {
        await _orders.record(o.id).put(txn, o.toMap());
      }
      await _plans.record(week.millisecondsSinceEpoch).put(txn, plan.toMap());
      return null;
    });
  }

  /// Removes the plan and cancels its undelivered orders.
  Future<void> delete(DateTime weekStart) {
    return _db.transaction((txn) async {
      final now = _clock();
      final week = mondayOf(weekStart);
      for (final o in await _allOrders(txn)) {
        if (o.weekStart == week && !o.isDelivered(now)) {
          await _orders.record(o.id).delete(txn);
        }
      }
      await _plans.record(week.millisecondsSinceEpoch).delete(txn);
    });
  }

  /// Returns an error message, or null on success.
  Future<String?> topUp(int amountRs) async {
    if (amountRs <= 0) return 'Enter an amount greater than zero';
    if (amountRs > maxTopUpRs) return 'Maximum is PKR $maxTopUpRs at a time';
    await _db.transaction((txn) async {
      await _settings.record('funds').put(txn, await _funds(txn) + amountRs);
    });
    return null;
  }
}

/// Profile, onboarding state and theme preference.
class SettingsRepository {
  SettingsRepository(this._db);

  final Database _db;

  Future<bool> hasEntered() async =>
      await _settings.record('entered').get(_db) as bool? ?? false;

  Future<void> setEntered({required bool value}) async =>
      _settings.record('entered').put(_db, value);

  Stream<Profile> watchProfile() =>
      _settings.record('profile').onSnapshot(_db).map(
            (s) => s == null
                ? const Profile()
                : Profile.fromMap((s.value as Map).cast<String, Object?>()),
          );

  Future<void> saveProfile(Profile profile) async =>
      _settings.record('profile').put(_db, profile.toMap());

  Stream<String> watchThemeMode() => _settings
      .record('themeMode')
      .onSnapshot(_db)
      .map((s) => s?.value as String? ?? 'system');

  Future<void> setThemeMode(String mode) async =>
      _settings.record('themeMode').put(_db, mode);
}
