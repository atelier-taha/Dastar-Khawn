import 'package:dastar_khaw_1/data/models.dart';
import 'package:dastar_khaw_1/data/repositories.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sembast/sembast_memory.dart';

// Wednesday 10 Dec 2025, 10:00. The week starts Monday 8 Dec.
final _wednesday = DateTime(2025, 12, 10, 10);
final _monday = DateTime(2025, 12, 8, 6);
final _week = mondayOf(_wednesday);

WeeklyPlan _plan({
  DayPlan meals =
      const DayPlan(breakfastId: 'bf_alo_bun', dinnerId: 'dn_daal_chawal'),
  DateTime? week,
}) =>
    WeeklyPlan(
      weekStart: week ?? _week,
      days: {for (final d in weekDays) d: meals},
      breakfastHour: 8,
      dinnerHour: 20,
    );

void main() {
  late Database db;
  late DateTime now;
  late PlanRepository repo;

  setUp(() async {
    db = await newDatabaseFactoryMemory().openDatabase('test.db');
    now = _wednesday;
    repo = PlanRepository(db, clock: () => now);
  });

  tearDown(() => db.close());

  Future<List<Order>> orders() => repo.watchOrders().first;

  Future<Wallet> wallet() async =>
      Wallet.from(await repo.watchFunds().first, await orders(), now);

  int sum(List<Order> list) => list.fold(0, (s, o) => s + o.totalRs);

  test('mondayOf returns Monday at midnight', () {
    expect(mondayOf(DateTime(2025, 12, 14, 23, 59)), DateTime(2025, 12, 8));
    expect(mondayOf(DateTime(2025, 12, 8)), DateTime(2025, 12, 8));
  });

  test('commit creates one order per meal and reserves the total', () async {
    now = _monday;
    expect(await repo.commit(_plan()), isNull);
    final list = await orders();
    expect(list, hasLength(14));
    final w = await wallet();
    expect(w.availableRs, PlanRepository.demoCreditRs - sum(list));
    expect(w.reservedRs, sum(list));
    expect(w.spentRs, 0);
  });

  test('a mid-week plan only charges meals still ahead', () async {
    // Wednesday 10:00: three breakfasts and two dinners have passed.
    await repo.commit(_plan());
    expect(await orders(), hasLength(9));
    final w = await wallet();
    expect(w.spentRs, 0);
    expect(w.deliveredMeals, 0);
  });

  test('re-saving and concurrent saves never charge twice', () async {
    await repo.commit(_plan());
    final first = await wallet();
    await Future.wait([repo.commit(_plan()), repo.commit(_plan())]);
    expect((await wallet()).availableRs, first.availableRs);
    expect(await orders(), hasLength(9));
  });

  test('a cheaper edit releases the difference', () async {
    await repo.commit(_plan());
    final full = await wallet();
    await repo.commit(_plan(meals: const DayPlan(breakfastId: 'bf_alo_bun')));
    expect((await wallet()).availableRs, greaterThan(full.availableRs));
  });

  test('an unaffordable plan changes nothing', () async {
    now = _monday;
    await repo.commit(_plan());
    final before = await wallet();
    String? error;
    var week = 1;
    while (error == null) {
      error = await repo.commit(
        _plan(week: DateTime(2025, 12, 8 + 7 * week++)),
      );
    }
    expect(error, contains('Not enough balance'));
    expect((await wallet()).availableRs, greaterThanOrEqualTo(0));
    expect((await wallet()).availableRs, lessThan(before.availableRs));
    expect(await repo.watchPlans().first, hasLength(week - 1));
  });

  test('a package is charged its price, prorated mid-week', () async {
    now = _monday;
    await repo.commit(_plan(), flatPriceRs: 2200);
    expect(sum(await orders()), 2200);

    await repo.delete(_week);
    now = _wednesday;
    await repo.commit(_plan(), flatPriceRs: 2200);
    expect(sum(await orders()), (2200 * 9 / 14).round());
  });

  test('delete refunds upcoming meals and keeps delivered ones', () async {
    now = _monday;
    await repo.commit(_plan());
    now = _wednesday;
    await repo.delete(_week);
    final left = await orders();
    expect(left, hasLength(5));
    expect(left.every((o) => o.isDelivered(now)), isTrue);
    expect(await repo.watchPlans().first, isEmpty);
    expect((await wallet()).reservedRs, 0);
  });

  test('an edit never refunds or repeats a delivered meal', () async {
    now = _monday;
    await repo.commit(_plan());
    now = _wednesday;
    await repo.commit(_plan(meals: const DayPlan(dinnerId: 'dn_daal_chawal')));
    final list = await orders();
    expect(list.where((o) => o.isDelivered(now)), hasLength(5));
    expect(list.map((o) => o.id).toSet(), hasLength(list.length));
  });

  test('past weeks and empty plans are rejected', () async {
    expect(
      await repo.commit(_plan(week: DateTime(2025, 11, 24))),
      'Past weeks cannot be planned',
    );
    expect(await repo.commit(_plan(meals: const DayPlan())), isNotNull);
    expect(await orders(), isEmpty);
  });

  test('order status follows the clock', () async {
    await repo.commit(_plan());
    final first = (await orders()).first; // Wednesday dinner
    expect(first.type, MealType.dinner);
    expect(first.statusAt(DateTime(2025, 12, 9)), OrderStatus.pending);
    expect(first.statusAt(DateTime(2025, 12, 10, 9)), OrderStatus.today);
    expect(first.statusAt(DateTime(2025, 12, 10, 21)), OrderStatus.delivered);
  });

  test('top-up validates the amount', () async {
    expect(await repo.topUp(0), isNotNull);
    expect(await repo.topUp(PlanRepository.maxTopUpRs + 1), isNotNull);
    expect(await repo.topUp(500), isNull);
    expect(await repo.watchFunds().first, PlanRepository.demoCreditRs + 500);
  });
}
