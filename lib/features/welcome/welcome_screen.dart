import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../profile/profile_form.dart';

/// Offline app, so there is no account: set up a local profile or continue
/// as a guest.
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  Future<void> _setUpProfile(BuildContext context, WidgetRef ref) async {
    final settings = ref.read(settingsRepositoryProvider);
    final session = ref.read(sessionProvider.notifier);
    final profile = await showDialog<Profile>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Student Profile'),
        content: SizedBox(
          width: 400,
          child: SingleChildScrollView(
            child: ProfileForm(
              initial: const Profile(),
              submitLabel: 'Save & Enter',
              onSubmit: (p) => Navigator.pop(context, p),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
    if (profile == null) return;
    await settings.saveProfile(profile);
    await session.enter();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(
                    Icons.restaurant_menu,
                    size: 72,
                    color: context.colors.primary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Dastar Khawn',
                    textAlign: TextAlign.center,
                    style: context.text.headlineLarge
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Weekly meal plans for hostel students. '
                    'Everything stays on this device.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: context.colors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 32),
                  FilledButton(
                    onPressed: () => _setUpProfile(context, ref),
                    child: const Text('Set Up My Profile'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () => ref.read(sessionProvider.notifier).enter(),
                    child: const Text('Continue as Guest'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
