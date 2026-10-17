import 'package:flutter/material.dart';
import '../../theme/colors.dart';
import '../../widgets/section_header.dart';
import '../menu/menu_screen.dart';
import '../plans/weekly_plan_option_screen.dart';
import '../plans/weekly_types.dart';
import 'widgets/explore_menu_cta.dart';
import 'widgets/home_header.dart';
import 'widgets/my_plans_section.dart';
import 'widgets/wallet_orders_card.dart';
import 'widgets/weekly_option_card.dart';

class HomeContentScreen extends StatelessWidget {
  const HomeContentScreen({super.key});

  static const _weeklyOptions = <WeeklyOptionVM>[
    WeeklyOptionVM(
      type: WeeklyPlanType.premium,
      title: 'Premium Weekly Plan',
      tagline: 'Chef specials • Highest quality meals • High protein',
      pricePerWeek: 3500,
      rating: 4.8,
      imageUrl: 'https://picsum.photos/seed/premium-week/200/200',
      badgeLabel: 'Premium',
      badgeColor: AppColors.accent,
    ),
    WeeklyOptionVM(
      type: WeeklyPlanType.value,
      title: 'Value Weekly Plan',
      tagline: 'Best balance of taste, portions, and student budget',
      pricePerWeek: 2800,
      rating: 4.6,
      imageUrl: 'https://picsum.photos/seed/value-week/200/200',
      badgeLabel: 'Popular',
      badgeColor: AppColors.primaryYellow,
    ),
    WeeklyOptionVM(
      type: WeeklyPlanType.saving,
      title: 'Saving Weekly Plan',
      tagline: 'Budget-friendly daily comfort food for hostel life',
      pricePerWeek: 2200,
      rating: 4.5,
      imageUrl: 'https://picsum.photos/seed/saving-week/200/200',
      badgeLabel: 'Saver',
      badgeColor: AppColors.success,
    ),
    WeeklyOptionVM(
      type: WeeklyPlanType.custom,
      title: 'Custom Weekly Plan',
      tagline: 'Choose your own breakfast & dinner for every day',
      pricePerWeek: null,
      rating: 4.7,
      imageUrl: 'https://picsum.photos/seed/custom-week/200/200',
      badgeLabel: 'Custom',
      badgeColor: Colors.blueGrey,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              // Top Header
              const HomeHeader(),
              const SizedBox(height: 12),

              // Wallet & Orders Overview
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.0),
                child: WalletOrdersCard(),
              ),
              const SizedBox(height: 12),

              // Explore Menu Banner
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                child: ExploreMenuCTA(
                  onTap: () => Navigator.of(context).pushNamed(MenuScreen.routeName),
                ),
              ),
              const SizedBox(height: 12),

              // My Plans Section
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.0),
                child: MyPlansSection(),
              ),
              const SizedBox(height: 12),

              // Weekly Meal Plans Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                child: SectionHeader(
                  title: 'Weekly Meal Plans',
                  actionLabel: 'View All',
                  onAction: () {
                    Navigator.of(context).pushNamed(
                      WeeklyPlanOptionScreen.routeName,
                      arguments: const WeeklyPlanArgs(type: WeeklyPlanType.value),
                    );
                  },
                ),
              ),
              const SizedBox(height: 4),

              // Weekly Options List
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                child: Column(
                  children: _weeklyOptions
                      .map((vm) => Padding(
                            padding: const EdgeInsets.only(bottom: 8.0),
                            child: WeeklyOptionCard(vm: vm),
                          ))
                      .toList(),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}