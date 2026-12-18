import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sembast/sembast.dart';

import 'models.dart';
import 'repositories.dart';

/// Overridden at startup (and in tests) with an open database.
final databaseProvider =
    Provider<Database>((ref) => throw UnimplementedError('database'));

/// Whether the user had passed the welcome screen when the app started.
final initiallyEnteredProvider = Provider<bool>((ref) => false);

final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final planRepositoryProvider = Provider(
  (ref) => PlanRepository(
    ref.watch(databaseProvider),
    clock: ref.watch(clockProvider),
  ),
);

final settingsRepositoryProvider =
    Provider((ref) => SettingsRepository(ref.watch(databaseProvider)));

final plansProvider = StreamProvider<List<WeeklyPlan>>(
  (ref) => ref.watch(planRepositoryProvider).watchPlans(),
);

final ordersProvider = StreamProvider<List<Order>>(
  (ref) => ref.watch(planRepositoryProvider).watchOrders(),
);

final fundsProvider = StreamProvider<int>(
  (ref) => ref.watch(planRepositoryProvider).watchFunds(),
);

/// Null until both funds and orders have loaded.
final walletProvider = Provider<Wallet?>((ref) {
  final funds = ref.watch(fundsProvider).value;
  final orders = ref.watch(ordersProvider).value;
  if (funds == null || orders == null) return null;
  return Wallet.from(funds, orders, ref.watch(clockProvider)());
});

final profileProvider = StreamProvider<Profile>(
  (ref) => ref.watch(settingsRepositoryProvider).watchProfile(),
);

final themeModeProvider = StreamProvider<ThemeMode>(
  (ref) => ref.watch(settingsRepositoryProvider).watchThemeMode().map(
        (name) => ThemeMode.values.asNameMap()[name] ?? ThemeMode.system,
      ),
);

class SessionController extends Notifier<bool> {
  @override
  bool build() => ref.watch(initiallyEnteredProvider);

  Future<void> enter() => _set(true);

  Future<void> leave() => _set(false);

  Future<void> _set(bool value) async {
    await ref.read(settingsRepositoryProvider).setEntered(value: value);
    state = value;
  }
}

final sessionProvider =
    NotifierProvider<SessionController, bool>(SessionController.new);
