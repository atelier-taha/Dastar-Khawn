import 'package:dastar_khaw_1/screens/menu/catalog.dart';
import 'package:flutter/material.dart';

// Screens
import '../menu/menu_screen.dart';
import '../plans/custom_weekly_plan_screen.dart';
import '../plans/weekly_plan_option_screen.dart';
import '../plans/weekly_types.dart';

// Data stores and catalog (for "My Plans")
import '../../utils/my_plans_store.dart';
// ignore: unused_import
import '../../menu/catalog.dart';
import '../../utils/wallet_orders_store.dart';



class HomeContentScreen extends StatelessWidget {
  const HomeContentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Weekly plan options shown in the list
    final weeklyOptions = <WeeklyOptionVM>[
      WeeklyOptionVM(
        type: WeeklyPlanType.premium,
        title: 'Premium Weekly Plan',
        tagline: 'Most tasty • Highest quality • Chef specials',
        pricePerWeek: 3500,
        rating: 4.8,
        imageUrl: 'https://picsum.photos/seed/premium-week/200/200',
        badgeLabel: 'Premium',
        badgeColor: Colors.deepOrange,
      ),
      WeeklyOptionVM(
        type: WeeklyPlanType.value,
        title: 'Value Weekly Plan',
        tagline: 'Best balance of taste and money',
        pricePerWeek: 2800,
        rating: 4.6,
        imageUrl: 'https://picsum.photos/seed/value-week/200/200',
        badgeLabel: 'Value',
        badgeColor: Colors.orange,
      ),
      WeeklyOptionVM(
        type: WeeklyPlanType.saving,
        title: 'Saving Weekly Plan',
        tagline: 'Cheapest option • Still good meals',
        pricePerWeek: 2200,
        rating: 4.5,
        imageUrl: 'https://picsum.photos/seed/saving-week/200/200',
        badgeLabel: 'Saving',
        badgeColor: Colors.green,
      ),
      WeeklyOptionVM(
        type: WeeklyPlanType.custom,
        title: 'Custom Weekly Plan',
        tagline: 'Create your own meals for the week',
        pricePerWeek: null,
        rating: 4.4,
        imageUrl: 'https://picsum.photos/seed/custom-week/200/200',
        badgeLabel: 'Custom',
        badgeColor: Colors.blueGrey,
      ),
    ];

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              // Header without search or tabs
              const _Header(),

              const SizedBox(height: 12),

              // Wallet + Orders summary card (now dynamic, with reserved + available)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.0),
                child: _WalletOrdersCard(),
              ),

              const SizedBox(height: 12),

              // Explore Full Menu CTA
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                child: _ExploreMenuCTA(
                  onTap: () => Navigator.of(context).pushNamed(MenuScreen.routeName),
                ),
              ),

              const SizedBox(height: 12),

              // My Plans section (expandable plan cards)
              const _MyPlansSection(),

              const SizedBox(height: 12),

              // Weekly Meal Plans header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                child: Row(
                  children: [
                    const Text('Weekly Meal Plans',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                    const Spacer(),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pushNamed(
                          WeeklyPlanOptionScreen.routeName,
                          arguments: WeeklyPlanArgs(type: WeeklyPlanType.value),
                        );
                      },
                      child: const Text('View All'),
                    ),
                  ],
                ),
              ),

              // Weekly options list
              ListView.separated(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemCount: weeklyOptions.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) => _WeeklyOptionCard(vm: weeklyOptions[i]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Gradient header with greeting only
class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFFF6F00), Color(0xFFFF8A65)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Hello, Student! 👋',
              style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
          SizedBox(height: 6),
          Text('What would you like to eat this month?',
              style: TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }
}

// Replace ONLY the _WalletOrdersCard widget with this corrected version.
// It fixes the constructor argument name to `reservedRs` (not `reservedOrdersRs` or `reserveOrdersRs`).



class _WalletOrdersCard extends StatelessWidget {
  const _WalletOrdersCard();

  String _rs(int v) => 'Rs $v';

  Future<void> _addMoneyDialog(BuildContext context) async {
    final ctrl = TextEditingController(text: '1000');
    final ok = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Money'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(prefixText: 'Rs '),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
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
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Added Rs $ok')));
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
            // DEFAULT STATE — use the correct constructor argument `reservedRs`
            final s = snap.data ??
                const WalletOrders(
                  availableRs: 10000,
                  reservedRs: 0,
                  completedOrders: 0,
                  pendingOrders: 0,
                );

            return Container(
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 12, offset: const Offset(0, 6))],
              ),
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: scheme.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.all(8),
                        child: Icon(Icons.account_balance_wallet, color: Colors.orange.shade700),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text('Balances', style: TextStyle(fontWeight: FontWeight.w600)),
                      ),
                      TextButton(
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () => _addMoneyDialog(context),
                        child: const Text('Add Money'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _BalancePill(
                          label: 'Available',
                          value: _rs(s.availableRs),
                          color: const Color(0xFF2E7D32),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _BalancePill(
                          label: 'Reserved',
                          value: _rs(s.reservedRs),
                          color: Colors.deepOrange,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Divider(color: scheme.outlineVariant),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _InfoPill(
                          icon: Icons.check_circle,
                          iconColor: Colors.green,
                          title: 'Completed',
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
        color: scheme.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          Icon(Icons.payments, color: color),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(color: scheme.onSurfaceVariant)),
              Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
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
        color: scheme.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: iconColor),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(color: scheme.onSurfaceVariant)),
              Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Purple/pink gradient card that navigates to the full menu
class _ExploreMenuCTA extends StatelessWidget {
  final VoidCallback onTap;
  const _ExploreMenuCTA({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        height: 120,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
            colors: [Color(0xFF7C4DFF), Color(0xFFFF4081)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 12, offset: Offset(0, 6))],
        ),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.18),
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.all(16),
              child: const Icon(Icons.restaurant_menu, color: Colors.white, size: 28),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Explore Full Menu',
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                  SizedBox(height: 6),
                  Text('Browse 50+ delicious items', style: TextStyle(color: Colors.white70)),
                ],
              ),
            ),
            Container(
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              padding: const EdgeInsets.all(8),
              child: Icon(Icons.arrow_right_alt, color: scheme.primary, size: 24),
            ),
          ],
        ),
      ),
    );
  }
}

// ========== My Plans (multiple plans as expandable cards) ==========

class _MyPlansSection extends StatefulWidget {
  const _MyPlansSection();

  @override
  State<_MyPlansSection> createState() => _MyPlansSectionState();
}

class _MyPlansSectionState extends State<_MyPlansSection> {
  late Future<List<CustomWeeklyPlan>> _loader;

  @override
  void initState() {
    super.initState();
    _loader = MyPlansStore.loadAllSorted();
  }

  Future<void> _refresh() async {
    setState(() {
      _loader = MyPlansStore.loadAllSorted();
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return FutureBuilder<List<CustomWeeklyPlan>>(
      future: _loader,
      builder: (context, snap) {
        final plans = snap.data ?? const <CustomWeeklyPlan>[];

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: Container(
            decoration: BoxDecoration(
              color: scheme.surface,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10)],
            ),
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('My Plans',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                    const Spacer(),
                    TextButton(
                      onPressed: () async {
                        await Navigator.of(context).pushNamed(CustomWeeklyPlanScreen.routeName);
                        await _refresh();
                      },
                      child: const Text('Add'),
                    ),
                  ],
                ),
                if (snap.connectionState == ConnectionState.waiting)
                  const LinearProgressIndicator()
                else if (plans.isEmpty)
                  const Text('No plans yet. Tap Add to create your first weekly plan.')
                else
                  Column(
                    children: [
                      for (int i = 0; i < plans.length; i++)
                        _PlanCardTile(index: i, plan: plans[i], onChanged: _refresh),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PlanCardTile extends StatefulWidget {
  final int index;
  final CustomWeeklyPlan plan;
  final Future<void> Function() onChanged;
  const _PlanCardTile({required this.index, required this.plan, required this.onChanged});

  @override
  State<_PlanCardTile> createState() => _PlanCardTileState();
}

class _PlanCardTileState extends State<_PlanCardTile> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final fmt = MaterialLocalizations.of(context);
    final ws = widget.plan.weekStart;
    final we = ws.add(const Duration(days: 6));
    final title =
        'Plan ${widget.index + 1} • ${fmt.formatShortDate(ws)} - ${fmt.formatShortDate(we)}';

    // Optional: show times under title
    String fmtHour(int? h) {
      if (h == null) return '—';
      return MaterialLocalizations.of(context)
          .formatTimeOfDay(TimeOfDay(hour: h, minute: 0), alwaysUse24HourFormat: false);
    }

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        children: [
          ListTile(
            title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text('Breakfast: ${fmtHour(widget.plan.breakfastHour)}  •  '
                'Dinner: ${fmtHour(widget.plan.dinnerHour)}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Edit',
                  icon: const Icon(Icons.edit),
                  onPressed: () async {
                    await Navigator.of(context).pushNamed(CustomWeeklyPlanScreen.routeName);
                    await widget.onChanged();
                  },
                ),
                IconButton(
                  tooltip: 'Delete',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    await MyPlansStore.delete(ws);
                    await widget.onChanged();
                  },
                ),
                Icon(_expanded ? Icons.expand_less : Icons.expand_more),
              ],
            ),
            onTap: () => setState(() => _expanded = !_expanded),
          ),
          if (_expanded) const Divider(height: 0),
          if (_expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: _PlanSummary(plan: widget.plan),
            ),
        ],
      ),
    );
  }
}

class _PlanSummary extends StatelessWidget {
  final CustomWeeklyPlan plan;
  const _PlanSummary({required this.plan});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        for (final d in kWeekDays) _dayRow(d, plan.days[d] ?? const DayPlan(), scheme),
      ],
    );
  }

  Widget _dayRow(String d, DayPlan dp, ColorScheme scheme) {
    final b = Catalog.byId(dp.breakfastId);
    final dn = Catalog.byId(dp.dinnerId);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 34, child: Text(d, style: const TextStyle(fontWeight: FontWeight.w700))),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              children: [
                _miniTile('Breakfast', b, scheme),
                const SizedBox(height: 6),
                _miniTile('Dinner', dn, scheme),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniTile(String label, MenuItem? item, ColorScheme scheme) {
    final title = item?.name ?? '—';
    final sub = item == null ? '' : 'Rs ${(item.priceCents / 100).round()} • ${item.calories} cal';
    return Row(
      children: [
        SizedBox(width: 74, child: Text('$label:', style: TextStyle(color: scheme.onSurfaceVariant))),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, overflow: TextOverflow.ellipsis),
              if (sub.isNotEmpty) Text(sub, style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12)),
            ],
          ),
        ),
        if (item != null) Icon(Icons.circle, size: 10, color: item.veg ? Colors.green : Colors.red),
      ],
    );
  }
}

// ========== Weekly options (unchanged) ==========

class WeeklyOptionVM {
  final WeeklyPlanType type;
  final String title;
  final String tagline;
  final int? pricePerWeek; // PKR
  final double rating;
  final String imageUrl;
  final String badgeLabel;
  final Color badgeColor;

  WeeklyOptionVM({
    required this.type,
    required this.title,
    required this.tagline,
    required this.pricePerWeek,
    required this.rating,
    required this.imageUrl,
    required this.badgeLabel,
    required this.badgeColor,
  });
}

class _WeeklyOptionCard extends StatelessWidget {
  final WeeklyOptionVM vm;
  const _WeeklyOptionCard({required this.vm});

  String get priceText => vm.pricePerWeek == null ? 'Varies/week' : 'Rs ${vm.pricePerWeek}/week';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: () {
        Navigator.of(context).pushNamed(
          WeeklyPlanOptionScreen.routeName,
          arguments: WeeklyPlanArgs(type: vm.type),
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 6))
          ],
        ),
        padding: const EdgeInsets.all(10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image + badge
            Stack(
              children: [
                _NetImage(url: vm.imageUrl, size: 84, borderRadius: 10),
                Positioned(
                  left: 6,
                  top: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: vm.badgeColor, borderRadius: BorderRadius.circular(12)),
                    child: Text(vm.badgeLabel, style: const TextStyle(color: Colors.white, fontSize: 11)),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 12),

            // Middle column
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(vm.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Icon(Icons.star, color: Colors.orange, size: 16),
                      Text(vm.rating.toStringAsFixed(1)),
                      const Icon(Icons.circle, size: 4, color: Colors.grey),
                      Text(vm.tagline, style: TextStyle(color: scheme.onSurfaceVariant)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(priceText, style: const TextStyle(color: Color(0xFF2E7D32), fontWeight: FontWeight.w700)),
                ],
              ),
            ),

            const SizedBox(width: 8),

            // Trailing button
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 86, maxWidth: 100),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pushNamed(
                      WeeklyPlanOptionScreen.routeName,
                      arguments: WeeklyPlanArgs(type: vm.type),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                  child: const Text('View'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ========== Helpers ==========

class _NetImage extends StatelessWidget {
  final String url;
  final double size;
  final double borderRadius;
  const _NetImage({required this.url, required this.size, this.borderRadius = 8});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.network(
        url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          width: size,
          height: size,
          color: scheme.surfaceVariant,
          alignment: Alignment.center,
          child: const Icon(Icons.image_not_supported, color: Colors.grey),
        ),
      ),
    );
  }
}