import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/models.dart';
import '../../data/providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider).value;
    final wallet = ref.watch(walletProvider);
    final plans = ref.watch(plansProvider).value;
    final themeMode = ref.watch(themeModeProvider).value ?? ThemeMode.system;

    if (profile == null || wallet == null || plans == null) {
      return const Scaffold(body: SafeArea(child: SkeletonList()));
    }
    final thisWeek = mondayOf(ref.watch(clockProvider)());
    final active = plans.where((p) => !p.weekStart.isBefore(thisWeek)).length;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          children: [
            PageBody(
              maxWidth: 560,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const GradientHeader(
                    title: 'Profile',
                    subtitle: 'Manage your account',
                  ),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Identity(
                          profile: profile,
                          stats: [
                            ('$active', 'Active plans'),
                            ('${wallet.deliveredMeals}', 'Meals delivered'),
                            (pkr(wallet.spentRs), 'Total spent'),
                          ],
                        ),
                        const SectionTitle('Appearance'),
                        SegmentedButton<ThemeMode>(
                          segments: const [
                            ButtonSegment(
                              value: ThemeMode.system,
                              label: Text('System'),
                            ),
                            ButtonSegment(
                              value: ThemeMode.light,
                              label: Text('Light'),
                            ),
                            ButtonSegment(
                              value: ThemeMode.dark,
                              label: Text('Dark'),
                            ),
                          ],
                          selected: {themeMode},
                          onSelectionChanged: (s) => ref
                              .read(settingsRepositoryProvider)
                              .setThemeMode(s.first.name),
                        ),
                        const SectionTitle('Account'),
                        Card(
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            children: [
                              ListTile(
                                leading: const Icon(Icons.person_outline),
                                title: const Text('Edit profile'),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () => context.go(Routes.editProfile),
                              ),
                              const Divider(height: 0),
                              ListTile(
                                leading: Icon(
                                  Icons.logout,
                                  color: context.colors.error,
                                ),
                                title: Text(
                                  'Exit to welcome',
                                  style: TextStyle(color: context.colors.error),
                                ),
                                onTap: () =>
                                    ref.read(sessionProvider.notifier).leave(),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Identity extends StatelessWidget {
  const _Identity({required this.profile, required this.stats});

  final Profile profile;
  final List<(String, String)> stats;

  @override
  Widget build(BuildContext context) {
    Widget line(IconData icon, String label, String value) => Padding(
          padding: const EdgeInsets.only(top: 8),
          child: MergeSemantics(
            child: Row(
              children: [
                Icon(icon, size: 18, semanticLabel: label),
                const SizedBox(width: 8),
                Expanded(child: Text(value.isEmpty ? '—' : value)),
              ],
            ),
          ),
        );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(profile.name, style: context.text.titleLarge),
            line(Icons.badge_outlined, 'Student ID', profile.studentId),
            line(Icons.email_outlined, 'Email', profile.email),
            line(Icons.location_on_outlined, 'Hostel', profile.hostelName),
            line(Icons.call_outlined, 'Phone', profile.phone),
            const Divider(height: 24),
            Row(
              children: [
                for (final (value, label) in stats)
                  Expanded(
                    child: MergeSemantics(
                      child: Column(
                        children: [
                          FittedBox(
                            child: Text(value, style: context.text.titleMedium),
                          ),
                          Text(
                            label,
                            textAlign: TextAlign.center,
                            style: context.text.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
