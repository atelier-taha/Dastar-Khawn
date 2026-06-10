import 'package:dastar_khaw_1/screens/menu/catalog.dart';
import 'package:flutter/material.dart';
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

    // Simple fees/taxes demo (customize if needed)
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
                leading: const Icon(Icons.calendar_month),
                title: Text('Week of ${_weekRange(context)}'),
                subtitle: Text('Meals selected: $mealsCount'),
              ),
            ),
            const SizedBox(height: 12),

            // Line items
            ...lineItems.map((li) => Card(
                  child: ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.network(
                        li.item.imageUrl,
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 50,
                          height: 50,
                          color: Theme.of(context).colorScheme.surfaceContainerHighest,
                          child: const Icon(Icons.image_not_supported),
                        ),
                      ),
                    ),
                    title: Text('${li.day} • ${li.label}: ${li.item.name}'),
                    subtitle: Text('₹${(li.item.priceCents / 100).toStringAsFixed(0)} • ${li.item.calories} cal'),
                    trailing: Icon(Icons.circle, size: 12, color: li.item.veg ? Colors.green : Colors.red),
                  ),
                )),

            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  children: [
                    _kv('Subtotal', '₹${(subtotalCents / 100).toStringAsFixed(0)}'),
                    const SizedBox(height: 6),
                    _kv('Delivery Fee', '₹${(deliveryFeeCents / 100).toStringAsFixed(0)}'),
                    const Divider(height: 20),
                    _kv('Total Payable', '₹${(totalPayableCents / 100).toStringAsFixed(0)}', bold: true),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Confirm and Save
            ElevatedButton.icon(
              onPressed: () async {
                await MyPlansStore.saveCurrentWeek(days);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context)
                    .showSnackBar(const SnackBar(content: Text('Weekly plan saved')));
                Navigator.of(context).pop(true); // return success flag
              },
              icon: const Icon(Icons.check_circle),
              label: const Text('Confirm & Save'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(48),
              ),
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
      Expanded(child: Text(k)),
      Text(v, style: TextStyle(fontWeight: bold ? FontWeight.w700 : FontWeight.w400)),
    ],
  );
}