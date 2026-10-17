import 'package:flutter/material.dart';
import '../../../theme/colors.dart';
import '../../../utils/formatters.dart';
import '../../../utils/wallet_orders_store.dart';

class WalletOrdersCard extends StatelessWidget {
  const WalletOrdersCard({super.key});

  Future<void> _addMoneyDialog(BuildContext context) async {
    final ctrl = TextEditingController(text: '1000');
    final ok = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Money to Wallet'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(prefixText: 'PKR ', labelText: 'Amount'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              final val = int.tryParse(ctrl.text.trim());
              Navigator.pop(ctx, val ?? 0);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
    if (ok != null && ok > 0) {
      await WalletOrdersStore.addMoney(ok);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Added ${FM.pkr(ok)} to wallet')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ValueListenableBuilder<int>(
      valueListenable: WalletOrdersStore.version,
      builder: (_, __, ___) {
        return FutureBuilder<WalletOrders>(
          future: WalletOrdersStore.load(),
          builder: (context, snap) {
            final s = snap.data ??
                const WalletOrders(
                  availableRs: 10000,
                  reservedRs: 0,
                  completedOrders: 0,
                  pendingOrders: 0,
                );

            return Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.lightYellow,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.primaryYellow.withValues(alpha: 0.3)),
                          ),
                          padding: const EdgeInsets.all(8),
                          child: const Icon(Icons.account_balance_wallet, color: AppColors.primaryYellowDark),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            'Student Wallet & Orders',
                            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                          ),
                        ),
                        FilledButton.icon(
                          onPressed: () => _addMoneyDialog(context),
                          icon: const Icon(Icons.add, size: 16),
                          label: const Text('Top Up'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _BalancePill(
                            label: 'Available',
                            value: FM.pkr(s.availableRs),
                            color: AppColors.success,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _BalancePill(
                            label: 'Reserved',
                            value: FM.pkr(s.reservedRs),
                            color: AppColors.primaryYellowDark,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Divider(color: scheme.outlineVariant),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _InfoPill(
                            icon: Icons.check_circle,
                            iconColor: AppColors.success,
                            title: 'Delivered',
                            value: '${s.completedOrders} orders',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _InfoPill(
                            icon: Icons.access_time,
                            iconColor: Colors.blue,
                            title: 'Pending',
                            value: '${s.pendingOrders} orders',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _BalancePill extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _BalancePill({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          Icon(Icons.payments_outlined, color: color, size: 20),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12)),
              Text(value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String value;

  const _InfoPill({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 20),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12)),
              Text(value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
            ],
          ),
        ],
      ),
    );
  }
}
