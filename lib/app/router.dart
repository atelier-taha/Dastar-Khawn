import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/providers.dart';
import '../features/home/home_screen.dart';
import '../features/menu/dish_screen.dart';
import '../features/menu/menu_screen.dart';
import '../features/orders/order_detail_screen.dart';
import '../features/orders/orders_screen.dart';
import '../features/plans/package_screen.dart';
import '../features/plans/plan_editor_screen.dart';
import '../features/profile/edit_profile_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/schedule/schedule_screen.dart';
import '../features/shell/app_shell.dart';
import '../features/welcome/welcome_screen.dart';

/// All locations in one place, so screens never build paths by hand.
abstract final class Routes {
  static const welcome = '/welcome';
  static const home = '/home';
  static const orders = '/orders';
  static const schedule = '/schedule';
  static const profile = '/profile';
  static const editProfile = '/profile/edit';
  static const menu = '/menu';

  static String order(String id) => '/orders/$id';
  static String dish(String id) => '/menu/$id';
  static String package(String id) => '/packages/$id';
  static String editPlan([DateTime? week]) =>
      week == null ? '/plan' : '/plan?week=${week.millisecondsSinceEpoch}';
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<bool>(ref.read(sessionProvider));
  ref
    ..listen(sessionProvider, (_, next) => refresh.value = next)
    ..onDispose(refresh.dispose);

  StatefulShellBranch tab(GoRoute route) =>
      StatefulShellBranch(routes: [route]);

  final router = GoRouter(
    initialLocation: Routes.home,
    refreshListenable: refresh,
    redirect: (context, state) {
      final entered = ref.read(sessionProvider);
      final atWelcome = state.matchedLocation == Routes.welcome;
      if (!entered) return atWelcome ? null : Routes.welcome;
      return atWelcome ? Routes.home : null;
    },
    routes: [
      GoRoute(
        path: Routes.welcome,
        builder: (_, __) => const WelcomeScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, __, shell) => AppShell(shell: shell),
        branches: [
          tab(
            GoRoute(
              path: Routes.home,
              builder: (_, __) => const HomeScreen(),
            ),
          ),
          tab(
            GoRoute(
              path: Routes.orders,
              builder: (_, __) => const OrdersScreen(),
              routes: [
                GoRoute(
                  path: ':id',
                  builder: (_, state) =>
                      OrderDetailScreen(id: state.pathParameters['id']!),
                ),
              ],
            ),
          ),
          tab(
            GoRoute(
              path: Routes.schedule,
              builder: (_, __) => const ScheduleScreen(),
            ),
          ),
          tab(
            GoRoute(
              path: Routes.profile,
              builder: (_, __) => const ProfileScreen(),
              routes: [
                GoRoute(
                  path: 'edit',
                  builder: (_, __) => const EditProfileScreen(),
                ),
              ],
            ),
          ),
        ],
      ),
      GoRoute(
        path: Routes.menu,
        builder: (_, __) => const MenuScreen(),
        routes: [
          GoRoute(
            path: ':id',
            builder: (_, state) => DishScreen(id: state.pathParameters['id']!),
          ),
        ],
      ),
      GoRoute(
        path: '/packages/:id',
        builder: (_, state) => PackageScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/plan',
        builder: (_, state) {
          final week = int.tryParse(state.uri.queryParameters['week'] ?? '');
          return PlanEditorScreen(
            week:
                week == null ? null : DateTime.fromMillisecondsSinceEpoch(week),
          );
        },
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
