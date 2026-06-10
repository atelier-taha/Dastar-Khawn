// ignore_for_file: unused_import
import 'package:dastar_khaw_1/screens/menu/catalog.dart';
import 'package:flutter/material.dart';
import '../../utils/my_plans_store.dart';
import '../../utils/wallet_orders_store.dart';
import '../../menu/catalog.dart';

class CustomWeeklyPlanScreen extends StatefulWidget {
  static const routeName = '/custom-plan';
  const CustomWeeklyPlanScreen({super.key});

  @override
  State<CustomWeeklyPlanScreen> createState() => _CustomWeeklyPlanScreenState();
}

class _CustomWeeklyPlanScreenState extends State<CustomWeeklyPlanScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _loading = true;

  // Which week are we editing?
  late DateTime _weekStart;

  // Selected menu item ids per day
  late final Map<String, String?> _breakfastSel;
  late final Map<String, String?> _dinnerSel;

  // One time for whole week
  int? _breakfastHour; // 7..11
  int? _dinnerHour;    // 18..22

  @override
  void initState() {
    super.initState();
    _weekStart = currentWeekStart();
    _breakfastSel = {for (final d in kWeekDays) d: null};
    _dinnerSel = {for (final d in kWeekDays) d: null};
    _loadForWeek(_weekStart);
  }

  Future<void> _loadForWeek(DateTime ws) async {
    setState(() => _loading = true);
    for (final d in kWeekDays) {
      _breakfastSel[d] = null;
      _dinnerSel[d] = null;
    }
    final existing = await MyPlansStore.load(ws);
    if (existing != null) {
      for (final d in kWeekDays) {
        _breakfastSel[d] = existing.days[d]?.breakfastId;
        _dinnerSel[d] = existing.days[d]?.dinnerId;
      }
      _breakfastHour = existing.breakfastHour;
      _dinnerHour = existing.dinnerHour;
    } else {
      _breakfastHour = null;
      _dinnerHour = null;
    }
    setState(() {
      _weekStart = ws;
      _loading = false;
    });
  }

  /// Calculate plan total (Rs) and meals count (pending orders increment)
  (int totalRs, int mealsCount) _calcTotals(CustomWeeklyPlan plan) {
    int totalRs = 0;
    int meals = 0;
    for (final d in kWeekDays) {
      final bp = Catalog.byId(plan.days[d]?.breakfastId);
      final dp = Catalog.byId(plan.days[d]?.dinnerId);
      if (bp != null) {
        totalRs += (bp.priceCents / 100).round();
        meals++;
      }
      if (dp != null) {
        totalRs += (dp.priceCents / 100).round();
        meals++;
      }
    }
    return (totalRs, meals);
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (_breakfastHour == null || _dinnerHour == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select delivery times for breakfast and dinner')),
      );
      return;
    }

    final days = <String, DayPlan>{};
    for (final d in kWeekDays) {
      days[d] = DayPlan(breakfastId: _breakfastSel[d], dinnerId: _dinnerSel[d]);
    }

    final plan = CustomWeeklyPlan(
      weekStart: _weekStart,
      days: days,
      breakfastHour: _breakfastHour,
      dinnerHour: _dinnerHour,
    );

    // Compute totals, then update wallet/orders store
    final (totalRs, mealsCount) = _calcTotals(plan);
    await WalletOrdersStore.applyPlanReservation(amountRs: totalRs, mealsCount: mealsCount);

    // Save the plan
    await MyPlansStore.save(plan);

    // Show receipt and then pop
    await _showReceipt(plan, totalRs: totalRs, mealsCount: mealsCount);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _showReceipt(CustomWeeklyPlan plan, {required int totalRs, required int mealsCount}) async {
    String fmtHour(int h) {
      final t = TimeOfDay(hour: h, minute: 0);
      return MaterialLocalizations.of(context).formatTimeOfDay(t, alwaysUse24HourFormat: false);
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        final fmt = MaterialLocalizations.of(ctx);
        final ws = plan.weekStart;
        final we = ws.add(const Duration(days: 6));
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 12),
              Text('Plan Confirmed', style: Theme.of(ctx).textTheme.titleMedium),
              const SizedBox(height: 6),
              Text('${fmt.formatShortDate(ws)} - ${fmt.formatShortDate(we)}',
                  style: TextStyle(color: Theme.of(ctx).colorScheme.onSurfaceVariant)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _ReceiptPill(icon: Icons.free_breakfast, label: 'Breakfast', value: plan.breakfastHour != null ? fmtHour(plan.breakfastHour!) : '—')),
                  const SizedBox(width: 8),
                  Expanded(child: _ReceiptPill(icon: Icons.dinner_dining, label: 'Dinner', value: plan.dinnerHour != null ? fmtHour(plan.dinnerHour!) : '—')),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: Text('Meals reserved:', style: TextStyle(color: Theme.of(ctx).colorScheme.onSurfaceVariant))),
                  Text('$mealsCount'),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(child: Text('Total reserved:', style: TextStyle(color: Theme.of(ctx).colorScheme.onSurfaceVariant))),
                  Text('Rs $totalRs', style: const TextStyle(fontWeight: FontWeight.w700)),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(44),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Done'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final fmt = MaterialLocalizations.of(context);
    final weekEnd = _weekStart.add(const Duration(days: 6));
    final weekLabel = 'Week of ${fmt.formatShortDate(_weekStart)} - ${fmt.formatShortDate(weekEnd)}';

    return Scaffold(
      appBar: AppBar(title: const Text('Custom Weekly Plan')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Week selector
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.calendar_month),
                        title: Text(weekLabel, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: const Text('Choose breakfast and dinner for each day'),
                        trailing: PopupMenuButton<String>(
                          onSelected: (v) async {
                            if (v == 'this') {
                              await _loadForWeek(currentWeekStart());
                            } else if (v == 'next') {
                              await _loadForWeek(currentWeekStart().add(const Duration(days: 7)));
                            } else if (v == 'pick') {
                              final picked = await showDatePicker(
                                context: context,
                                firstDate: DateTime.now().subtract(const Duration(days: 365)),
                                lastDate: DateTime.now().add(const Duration(days: 365)),
                                initialDate: _weekStart,
                              );
                              if (picked != null) {
                                await _loadForWeek(mondayStartOf(picked));
                              }
                            }
                          },
                          itemBuilder: (c) => const [
                            PopupMenuItem(value: 'this', child: Text('This week')),
                            PopupMenuItem(value: 'next', child: Text('Next week')),
                            PopupMenuItem(value: 'pick', child: Text('Pick another week...')),
                          ],
                          icon: const Icon(Icons.more_horiz),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Delivery times (one for whole week)
                    _TimesCard(
                      breakfastHour: _breakfastHour,
                      dinnerHour: _dinnerHour,
                      onChangedBreakfast: (h) => setState(() => _breakfastHour = h),
                      onChangedDinner: (h) => setState(() => _dinnerHour = h),
                    ),

                    const SizedBox(height: 12),

                    // Day editors
                    ...kWeekDays.map((d) => _DayDropdowns(
                          day: d,
                          breakfastValue: _breakfastSel[d],
                          dinnerValue: _dinnerSel[d],
                          onChangedBreakfast: (id) => setState(() => _breakfastSel[d] = id),
                          onChangedDinner: (id) => setState(() => _dinnerSel[d] = id),
                        )),

                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _save,
                      icon: const Icon(Icons.save),
                      label: const Text('Confirm Plan'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(48),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _TimesCard extends StatelessWidget {
  final int? breakfastHour; // 7..11
  final int? dinnerHour;    // 18..22
  final ValueChanged<int?> onChangedBreakfast;
  final ValueChanged<int?> onChangedDinner;

  const _TimesCard({
    required this.breakfastHour,
    required this.dinnerHour,
    required this.onChangedBreakfast,
    required this.onChangedDinner,
  });

  List<int> get _breakfastHours => [7, 8, 9, 10, 11];
  List<int> get _dinnerHours => [18, 19, 20, 21, 22];

  String _formatHour(BuildContext context, int hour24) {
    final time = TimeOfDay(hour: hour24, minute: 0);
    return MaterialLocalizations.of(context)
        .formatTimeOfDay(time, alwaysUse24HourFormat: false);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            const Align(
              alignment: Alignment.centerLeft,
              child: Text('Delivery Times (same for whole week)',
                  style: TextStyle(fontWeight: FontWeight.w700)),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: breakfastHour,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'Breakfast time',
                      prefixIcon: const Icon(Icons.free_breakfast),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    items: _breakfastHours
                        .map((h) => DropdownMenuItem<int>(
                              value: h,
                              child: Text(_formatHour(context, h)),
                            ))
                        .toList(),
                    onChanged: onChangedBreakfast,
                    validator: (v) => v == null ? 'Select breakfast time' : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: dinnerHour,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'Dinner time',
                      prefixIcon: const Icon(Icons.dinner_dining),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    items: _dinnerHours
                        .map((h) => DropdownMenuItem<int>(
                              value: h,
                              child: Text(_formatHour(context, h)),
                            ))
                        .toList(),
                    onChanged: onChangedDinner,
                    validator: (v) => v == null ? 'Select dinner time' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Note: Times apply to all days in the selected week.',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayDropdowns extends StatelessWidget {
  final String day;
  final String? breakfastValue;
  final String? dinnerValue;
  final ValueChanged<String?> onChangedBreakfast;
  final ValueChanged<String?> onChangedDinner;

  const _DayDropdowns({
    required this.day,
    required this.breakfastValue,
    required this.dinnerValue,
    required this.onChangedBreakfast,
    required this.onChangedDinner,
  });

  @override
  Widget build(BuildContext context) {
    // ignore: unused_local_variable
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Row(
              children: [
                Text(day, style: const TextStyle(fontWeight: FontWeight.w700)),
                const Spacer(),
                IconButton(
                  tooltip: 'Clear day',
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    onChangedBreakfast(null);
                    onChangedDinner(null);
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: breakfastValue,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: 'Breakfast',
                prefixIcon: const Icon(Icons.free_breakfast),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
              items: breakfastMenu
                  .map((i) => DropdownMenuItem<String>(value: i.id, child: _ItemRow(i)))
                  .toList(),
              onChanged: onChangedBreakfast,
              validator: (v) => v == null || v.isEmpty ? 'Select breakfast' : null,
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: dinnerValue,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: 'Dinner',
                prefixIcon: const Icon(Icons.dinner_dining),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
              items: dinnerMenu
                  .map((i) => DropdownMenuItem<String>(value: i.id, child: _ItemRow(i)))
                  .toList(),
              onChanged: onChangedDinner,
              validator: (v) => v == null || v.isEmpty ? 'Select dinner' : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// Simplified row WITHOUT food pictures, showing PKR (Rs) prices.
class _ItemRow extends StatelessWidget {
  final MenuItem item;
  const _ItemRow(this.item);

  @override
  Widget build(BuildContext context) {
    final rupees = (item.priceCents / 100).round();
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(child: Text(item.name, overflow: TextOverflow.ellipsis)),
        const SizedBox(width: 8),
        Text('Rs $rupees • ${item.calories} cal',
            style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12)),
        const SizedBox(width: 6),
        Icon(Icons.circle, size: 10, color: item.veg ? Colors.green : Colors.red),
      ],
    );
  }
}

class _ReceiptPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ReceiptPill({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: Colors.orange),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(color: scheme.onSurfaceVariant)),
                Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}