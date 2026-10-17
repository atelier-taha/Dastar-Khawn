import 'package:flutter/material.dart';
import '../menu/catalog.dart';
import '../../utils/formatters.dart';
import '../../utils/my_plans_store.dart';

class PlanReceiptArgs {
  final Map<String, DayPlan> days; // Mon..Sun with breakfastId/dinnerId
  const PlanReceiptArgs({required this.days});
}

class PlanReceiptScreen extends StatelessWidget {
  static const routeName = '/plan-receipt';
  final Map<String, DayPlan> days;

  const PlanReceiptScreen({super.key, required this.days});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    // Build line items and totals
    int totalCents = 0;
    int mealsCount = 0;

    final lineItems = <_LineItem>[];
    for (final d in kWeekDays) {
      final dp = days[d] ?? const DayPlan();
      final b = Catalog.byId(dp.breakfastId);
      final dn = Catalog.byId(dp.dinnerId);

      if (b != null) {
        totalCents += b.priceCents;
        mealsCount += 1;
        lineItems.add(_LineItem(day: d, label: 'Breakfast', item: b));
      }
      if (dn != null) {
        totalCents += dn.priceCents;
        mealsCount += 1;
        lineItems.add(_LineItem(day: d, label: 'Dinner', item: dn));
      }
    }

    final deliveryFeeCents = 0; // weekly delivery included (example)
    final subtotalCents = totalCents;
    final totalPayableCents = subtotalCents + deliveryFeeCents;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weekly Plan Receipt'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: ListTile(
                leading: Icon(Icons.calendar_month, color: scheme.primary),
                title: Text('Week of ${_weekRange(context)}'),
                subtitle: Text('Total meals selected: $mealsCount'),
              ),
            ),
            const SizedBox(height: 12),

            // Line items
            ...lineItems.map((li) => Card(
                  child: ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        li.item.imageUrl,
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 50,
                          height: 50,
                          color: scheme.surfaceContainerHighest,
                          child: const Icon(Icons.fastfood, size: 24),
                        ),
                      ),
                    ),
                    title: Text('${li.day} • ${li.label}: ${li.item.name}'),
                    subtitle: Text('${FM.pkr(li.item.priceCents / 100)} • ${li.item.calories} cal'),
                    trailing: Icon(
                      Icons.circle,
                      size: 12,
                      color: li.item.veg ? Colors.green : Colors.red,
                    ),
                  ),
                )),

            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    _kv('Subtotal', FM.pkr(subtotalCents / 100)),
                    const SizedBox(height: 8),
                    _kv('Delivery Fee', FM.pkr(deliveryFeeCents / 100)),
                    const Divider(height: 24),
                    _kv('Total Payable', FM.pkr(totalPayableCents / 100), bold: true),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Confirm and Save button
            FilledButton.icon(
              onPressed: () async {
                await MyPlansStore.saveCurrentWeek(days);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Weekly plan confirmed and saved!')),
                );
                Navigator.of(context).pop(true);
              },
              icon: const Icon(Icons.check_circle),
              label: const Text('Confirm & Save Plan'),
            ),
          ],
        ),
      ),
    );
  }

  String _weekRange(BuildContext context) {
    final ws = currentWeekStart();
    final end = ws.add(const Duration(days: 6));
    final fmt = MaterialLocalizations.of(context);
    return '${fmt.formatShortDate(ws)} - ${fmt.formatShortDate(end)}';
  }
}

class _LineItem {
  final String day;
  final String label;
  final MenuItem item;
  _LineItem({required this.day, required this.label, required this.item});
}

Widget _kv(String k, String v, {bool bold = false}) {
  return Row(
    children: [
      Expanded(
        child: Text(
          k,
          style: TextStyle(fontWeight: bold ? FontWeight.w700 : FontWeight.w400),
        ),
      ),
      Text(
        v,
        style: TextStyle(
          fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
          fontSize: bold ? 16 : 14,
        ),
      ),
    ],
  );
}