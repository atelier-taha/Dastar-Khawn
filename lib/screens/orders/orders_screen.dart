import 'package:flutter/material.dart';
import '../../theme/colors.dart';
import '../../widgets/empty_state.dart';
import 'order_detail_screen.dart';

class OrdersScreen extends StatelessWidget {
  static const routeName = '/orders';
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const orders = [
      _OrderVM('#1001', 'Mon, 1 Dec', 'pending', 350),
      _OrderVM('#1002', 'Tue, 2 Dec', 'confirmed', 180),
      _OrderVM('#1003', 'Wed, 3 Dec', 'delivered', 450),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Orders'),
      ),
      body: orders.isEmpty
          ? const EmptyState(
              icon: Icons.receipt_long,
              title: 'No Orders Yet',
              message: 'Your meal orders and delivery statuses will show up here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: orders.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final o = orders[i];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.receipt_long),
                    title: Text('${o.id} • ${o.date}'),
                    subtitle: Text('PKR ${o.total}'),
                    trailing: _statusChip(o.status),
                    onTap: () {
                      Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => OrderDetailScreen(
                          orderId: o.id,
                          date: o.date,
                          status: o.status,
                          total: o.total,
                        ),
                      ));
                    },
                  ),
                );
              },
            ),
    );
  }

  Widget _statusChip(String status) {
    final color = switch (status.toLowerCase()) {
      'pending' => AppColors.accent,
      'confirmed' => Colors.blue,
      'delivered' => AppColors.success,
      'cancelled' => AppColors.danger,
      _ => Colors.grey,
    };
    return Chip(
      label: Text(status),
      backgroundColor: color.withValues(alpha: 0.15),
      labelStyle: TextStyle(color: color, fontWeight: FontWeight.w600),
      side: BorderSide(color: color),
    );
  }
}

class _OrderVM {
  final String id;
  final String date;
  final String status;
  final int total;
  const _OrderVM(this.id, this.date, this.status, this.total);
}