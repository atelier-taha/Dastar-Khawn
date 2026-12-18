import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/widgets.dart';
import '../../data/catalog.dart';
import '../../data/providers.dart';

class OrderDetailScreen extends ConsumerWidget {
  const OrderDetailScreen({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider).value;
    final order = orders?.where((o) => o.id == id).firstOrNull;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          order == null
              ? 'Order'
              : '${formatDay(order.deliverAt)} • ${mealName(order.type)}',
        ),
      ),
      body: orders == null
          ? const SkeletonList()
          : order == null
              ? const EmptyState(
                  icon: Icons.receipt_long,
                  title: 'Order not found',
                  message: 'This order was cancelled.',
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    PageBody(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: StatusBadge(
                              status:
                                  order.statusAt(ref.watch(clockProvider)()),
                            ),
                          ),
                          ListTile(
                            leading: const Icon(Icons.schedule),
                            title: const Text('Delivery by'),
                            subtitle: Text(
                              formatHour(context, order.deliverAt.hour),
                            ),
                          ),
                          ListTile(
                            leading: const Icon(Icons.payments),
                            title: const Text('Total'),
                            subtitle: Text(pkr(order.totalRs)),
                          ),
                          const SectionTitle('Dish'),
                          if (menuItem(order.itemId) case final item?)
                            Card(
                              child: ListTile(
                                leading: const Icon(Icons.restaurant),
                                title: Text(item.name),
                                subtitle: Text('${item.calories} cal'),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }
}
