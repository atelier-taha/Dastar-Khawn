import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../core/format.dart';
import '../../core/widgets.dart';
import '../../data/catalog.dart';
import '../../data/providers.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider).value?.reversed.toList();
    final now = ref.watch(clockProvider)();

    return Scaffold(
      appBar: AppBar(title: const Text('My Orders')),
      body: orders == null
          ? const SkeletonList()
          : orders.isEmpty
              ? const EmptyState(
                  icon: Icons.receipt_long,
                  title: 'No orders yet',
                  message: 'Confirm a weekly plan and your daily meal orders '
                      'will show up here.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: orders.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final order = orders[i];
                    return PageBody(
                      child: Card(
                        clipBehavior: Clip.antiAlias,
                        child: ListTile(
                          title: Text(
                            '${formatDay(order.deliverAt)} • '
                            '${mealName(order.type)}',
                          ),
                          subtitle: Text(
                            '${menuItem(order.itemId)?.name ?? 'Meal'} • '
                            '${pkr(order.totalRs)}',
                          ),
                          trailing: StatusBadge(status: order.statusAt(now)),
                          onTap: () => context.go(Routes.order(order.id)),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
