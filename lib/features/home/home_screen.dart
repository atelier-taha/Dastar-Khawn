import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/catalog.dart';
import '../../data/providers.dart';
import 'my_plans.dart';
import 'wallet_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.watch(profileProvider).value?.name ?? 'Guest';
    final greeting = name == 'Guest' ? 'Student' : name.split(' ').first;

    final overview = <Widget>[
      const WalletCard(),
      const SizedBox(height: 12),
      Card(
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          contentPadding: const EdgeInsets.all(12),
          leading: Icon(Icons.restaurant_menu, color: context.colors.primary),
          title: const Text('Explore full menu'),
          subtitle: const Text('Browse breakfast and dinner dishes'),
          trailing: const Icon(Icons.arrow_forward),
          onTap: () => context.push(Routes.menu),
        ),
      ),
      const SizedBox(height: 12),
      const MyPlans(),
    ];
    final packages = <Widget>[
      const SectionTitle('Weekly Meal Plans'),
      for (final package in planPackages) ...[
        _PackageCard(package: package),
        const SizedBox(height: 8),
      ],
      Card(
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          leading: const Icon(Icons.tune),
          title: const Text('Custom Weekly Plan'),
          subtitle: const Text('Choose every breakfast and dinner yourself'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push(Routes.editPlan()),
        ),
      ),
    ];

    Widget column(List<Widget> children) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        );

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 840;
            return ListView(
              children: [
                PageBody(
                  maxWidth: wide ? 1100 : 680,
                  child: column([
                    GradientHeader(
                      title: 'Hello, $greeting!',
                      subtitle: 'What would you like to eat this week?',
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: wide
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: column(overview)),
                                const SizedBox(width: 16),
                                Expanded(child: column(packages)),
                              ],
                            )
                          : column([...overview, ...packages]),
                    ),
                  ]),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _PackageCard extends StatelessWidget {
  const _PackageCard({required this.package});

  final PlanPackage package;

  @override
  Widget build(BuildContext context) => Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push(Routes.package(package.id)),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: FoodImage(
                    url: package.imageUrl,
                    label: package.title,
                    width: 80,
                    height: 80,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(package.title, style: context.text.titleSmall),
                      Text(
                        package.tagline,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.bodySmall,
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 8,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.star,
                                size: 16,
                                color: context.brand.pending,
                                semanticLabel: 'Rating',
                              ),
                              const SizedBox(width: 2),
                              Text('${package.rating}'),
                            ],
                          ),
                          Text(
                            '${pkr(package.priceRs)}/week',
                            style: TextStyle(
                              color: context.brand.success,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ),
      );
}
