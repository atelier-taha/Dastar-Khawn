import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets.dart';
import '../../data/providers.dart';
import 'profile_form.dart';

class EditProfileScreen extends ConsumerWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider).value;
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: profile == null
          ? const SkeletonList()
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: PageBody(
                maxWidth: 480,
                child: ProfileForm(
                  initial: profile,
                  submitLabel: 'Save Profile',
                  onSubmit: (value) async {
                    await ref
                        .read(settingsRepositoryProvider)
                        .saveProfile(value);
                    if (!context.mounted) return;
                    showMessage(context, 'Profile updated');
                    context.pop();
                  },
                ),
              ),
            ),
    );
  }
}
