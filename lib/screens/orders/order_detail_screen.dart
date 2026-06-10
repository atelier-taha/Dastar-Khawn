import 'package:flutter/material.dart';

class OrderDetailScreen extends StatelessWidget {
  static const routeName = '/order';
  final String orderId;
  final String date;
  final String status;
  final int total;

  const OrderDetailScreen({
    super.key,
    required this.orderId,
    required this.date,
    required this.status,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Order $orderId')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: const Icon(Icons.calendar_today),
            title: const Text('Date'),
            subtitle: Text(date),
          ),
          ListTile(
            leading: const Icon(Icons.flag),
            title: const Text('Status'),
            subtitle: Text(status),
          ),
          ListTile(
            leading: const Icon(Icons.payments),
            title: const Text('Total'),
            subtitle: Text('PKR $total'),
          ),
          const SizedBox(height: 12),
          const Text('Items', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          const Card(
            child: ListTile(
              leading: Icon(Icons.fastfood),
              title: Text('Chicken Biryani'),
              subtitle: Text('1x • PKR 350'),
            ),
          ),
        ],
      ),
    );
  }
}