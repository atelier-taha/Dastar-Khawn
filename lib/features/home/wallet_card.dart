import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/providers.dart';
import '../../data/repositories.dart';

class WalletCard extends ConsumerWidget {
  const WalletCard({super.key});

  Future<void> _topUp(BuildContext context, WidgetRef ref) async {
    final repository = ref.read(planRepositoryProvider);
    final amount = await showDialog<int>(
      context: context,
      builder: (_) => const _TopUpDialog(),
    );
    if (amount == null) return;
    final error = await repository.topUp(amount);
    if (!context.mounted) return;
    showMessage(context, error ?? 'Added ${pkr(amount)} to wallet');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wallet = ref.watch(walletProvider);
    if (wallet == null) return const Skeleton(height: 190, radius: 16);

    Widget figure(String label, Widget value) => Expanded(
          child: MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [Text(label, style: context.text.bodySmall), value],
            ),
          ),
        );
    final big = context.text.titleLarge?.copyWith(fontWeight: FontWeight.w800);
    final small =
        context.text.titleSmall?.copyWith(fontWeight: FontWeight.w700);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Icon(
                  Icons.account_balance_wallet,
                  color: context.colors.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child:
                      Text('Student Wallet', style: context.text.titleMedium),
                ),
                FilledButton.icon(
                  onPressed: () => _topUp(context, ref),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Top Up'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                figure(
                  'Available',
                  AnimatedMoney(
                    wallet.availableRs,
                    style: big?.copyWith(color: context.brand.success),
                  ),
                ),
                figure(
                    'Reserved', AnimatedMoney(wallet.reservedRs, style: big)),
              ],
            ),
            const Divider(height: 24),
            Row(
              children: [
                figure(
                  'Meals delivered',
                  Text('${wallet.deliveredMeals}', style: small),
                ),
                figure(
                  'Meals pending',
                  Text('${wallet.pendingMeals}', style: small),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TopUpDialog extends StatefulWidget {
  const _TopUpDialog();

  @override
  State<_TopUpDialog> createState() => _TopUpDialogState();
}

class _TopUpDialogState extends State<_TopUpDialog> {
  final _amount = TextEditingController(text: '1000');
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _submit() {
    final value = int.tryParse(_amount.text.trim());
    if (value == null || value <= 0) {
      setState(() => _error = 'Enter a valid amount');
    } else if (value > PlanRepository.maxTopUpRs) {
      setState(() => _error = 'Maximum is ${pkr(PlanRepository.maxTopUpRs)}');
    } else {
      Navigator.pop(context, value);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Add Money'),
        content: TextField(
          controller: _amount,
          autofocus: true,
          keyboardType: TextInputType.number,
          onSubmitted: (_) => _submit(),
          decoration: InputDecoration(
            labelText: 'Amount',
            prefixText: 'PKR ',
            errorText: _error,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(onPressed: _submit, child: const Text('Add')),
        ],
      );
}
