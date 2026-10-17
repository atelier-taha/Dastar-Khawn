import 'package:flutter/material.dart';
import 'models/menu_item.dart';
import 'screens/auth/edit_guest_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/profile_screen.dart';
import 'screens/orders/orders_screen.dart';
import 'screens/planner/weekly_planner_screen.dart';
import 'screens/menu/menu_screen.dart';
import 'screens/menu/item_detail_screen.dart';
import 'screens/plans/weekly_plan_option_screen.dart';
import 'screens/plans/weekly_types.dart';
import 'screens/plans/custom_weekly_plan_screen.dart';
import 'screens/plans/plan_receipt_screen.dart';

class AppRoutes {
  static Map<String, WidgetBuilder> get map => {
        HomeScreen.routeName: (_) => const HomeScreen(),
        LoginScreen.routeName: (_) => const LoginScreen(),
        ProfileScreen.routeName: (_) => const ProfileScreen(),
        EditGuestProfileScreen.routeName: (ctx) => const EditGuestProfileScreen(),
        OrdersScreen.routeName: (_) => const OrdersScreen(),
        WeeklyPlannerScreen.routeName: (_) => const WeeklyPlannerScreen(),
        MenuScreen.routeName: (ctx) {
          final args = ModalRoute.of(ctx)?.settings.arguments;
          return MenuScreen(initialQuery: (args is MenuArgs) ? args.initialQuery : null);
        },
        WeeklyPlanOptionScreen.routeName: (ctx) {
          final args = ModalRoute.of(ctx)?.settings.arguments;
          return WeeklyPlanOptionScreen(
            type: (args is WeeklyPlanArgs) ? args.type : WeeklyPlanType.value,
          );
        },
        CustomWeeklyPlanScreen.routeName: (_) => const CustomWeeklyPlanScreen(),
        PlanReceiptScreen.routeName: (ctx) {
          final args = ModalRoute.of(ctx)?.settings.arguments;
          if (args is PlanReceiptArgs) {
            return PlanReceiptScreen(days: args.days);
          }
          // Fallback empty
          return const PlanReceiptScreen(days: {});
        },
        ItemDetailScreen.routeName: (ctx) {
          final args = ModalRoute.of(ctx)?.settings.arguments;
          if (args is MenuItem) {
            return ItemDetailScreen.fromMenuItem(args);
          }
          return const ItemDetailScreen(
            title: 'Dish Details',
            price: 'PKR 150',
            category: 'General',
          );
        },
      };

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) => null;
}