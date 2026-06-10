import 'package:dastar_khaw_1/screens/auth/edit_guest_screen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../utils/session.dart';
import '../../utils/guest_profile_store.dart';
//import 'edit_guest_profile_screen.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  static const routeName = '/profile';
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _loading = true;
  bool _isGuest = true;
  User? _user;
  GuestProfile _guest = const GuestProfile();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final isGuest = await Session.isGuest();
    User? user;
    try {
      user = FirebaseAuth.instance.currentUser;
    } catch (_) {
      user = null;
    }
    GuestProfile guest = const GuestProfile();
    if (isGuest || user == null) {
      guest = await GuestProfileStore.load();
    }
    setState(() {
      _isGuest = isGuest || user == null;
      _user = user;
      _guest = guest;
      _loading = false;
    });
  }

  Future<void> _signOut() async {
    try {
      if (_isGuest) {
        await Session.setGuest(false);
      } else {
        await FirebaseAuth.instance.signOut();
        await Session.setGuest(false);
      }
    } catch (_) {}
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(LoginScreen.routeName, (route) => false);
  }

  Future<void> _editGuest() async {
    final changed = await Navigator.of(context).push<bool>(MaterialPageRoute(
      builder: (_) => EditGuestProfileScreen(initial: _guest),
      settings: const RouteSettings(name: EditGuestProfileScreen.routeName),
    ));
    if (changed == true) {
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    // ignore: unused_local_variable
    final scheme = Theme.of(context).colorScheme;

    if (_loading) {
      return const Scaffold(
        body: SafeArea(
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    // Derive display values
    final name = _isGuest
        ? (_guest.name.isNotEmpty ? _guest.name : 'Guest')
        : (_user?.displayName?.trim().isNotEmpty == true ? _user!.displayName! : 'User');

    final email = _isGuest
        ? (_guest.email.isNotEmpty ? _guest.email : '—')
        : (_user?.email ?? '—');

    final studentId = _isGuest
        ? (_guest.studentId.isNotEmpty ? _guest.studentId : '—')
        : (_user?.uid ?? '—');

    final avatar = _user?.photoURL;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Gradient header
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text('Profile',
                            style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
                        SizedBox(height: 6),
                        Text('Manage your account', style: TextStyle(color: Colors.white70)),
                      ],
                    ),
                  ),

                  // Overlap effect
                  Transform.translate(
                    offset: const Offset(0, -22),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0),
                      child: _ProfileCard(
                        name: name,
                        email: email,
                        studentId: studentId,
                        avatarUrl: avatar,
                      ),
                    ),
                  ),

                  const SizedBox(height: 4),

                  // Hostel info (from guest profile when guest)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0),
                    child: _HostelInfoCard(
                      hostelName: _guest.hostelName.isNotEmpty ? _guest.hostelName : '—',
                      phone: _guest.phone.isNotEmpty ? _guest.phone : '—',
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Settings (Edit Profile works in guest mode)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0),
                    child: _SettingsCard(
                      onSignOut: _signOut,
                      isGuest: _isGuest,
                      onEdit: _isGuest
                          ? _editGuest
                          : () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Edit Profile is only enabled for Guest in this demo')),
                              );
                            },
                    ),
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final String name;
  final String email;
  final String studentId;
  final String? avatarUrl;

  const _ProfileCard({
    required this.name,
    required this.email,
    required this.studentId,
    this.avatarUrl,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 12)],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              avatarUrl != null
                  ? CircleAvatar(radius: 26, backgroundImage: NetworkImage(avatarUrl!))
                  : const CircleAvatar(
                      radius: 26,
                      backgroundColor: Colors.orange,
                      child: Icon(Icons.restaurant_menu, color: Colors.white),
                    ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    _KeyVal(icon: Icons.badge_outlined, value: 'Student ID: $studentId'),
                    const SizedBox(height: 4),
                    _KeyVal(icon: Icons.email_outlined, value: email),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Row(
            children: const [
              Expanded(child: _StatItem(value: '0', label: 'Active\nPlans')),
              Expanded(child: _StatItem(value: '0', label: 'Meals\nEaten')),
              Expanded(child: _StatItem(value: '0', label: 'Total\nSaved')),
            ],
          ),
        ],
      ),
    );
  }
}

class _KeyVal extends StatelessWidget {
  final IconData icon;
  final String value;
  const _KeyVal({required this.icon, required this.value});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, size: 16, color: scheme.onSurfaceVariant),
        const SizedBox(width: 6),
        Expanded(child: Text(value, style: TextStyle(color: scheme.onSurfaceVariant))),
      ],
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  const _StatItem({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(label, textAlign: TextAlign.center, style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12)),
      ],
    );
  }
}

class _HostelInfoCard extends StatelessWidget {
  final String hostelName;
  final String phone;

  const _HostelInfoCard({required this.hostelName, required this.phone});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Hostel Information', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          _InfoLine(icon: Icons.location_on_outlined, title: 'Hostel Name', value: hostelName.isEmpty ? '—' : hostelName),
          const SizedBox(height: 8),
          _InfoLine(icon: Icons.call_outlined, title: 'Phone Number', value: phone.isEmpty ? '—' : phone),
        ],
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  const _InfoLine({required this.icon, required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: scheme.onSurfaceVariant),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(color: scheme.onSurfaceVariant)),
              const SizedBox(height: 2),
              Text(value),
            ],
          ),
        ),
      ],
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final VoidCallback onSignOut;
  final bool isGuest;
  final VoidCallback onEdit;

  const _SettingsCard({
    required this.onSignOut,
    required this.isGuest,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.person_outline, color: Colors.blue),
            title: const Text('Edit Profile'),
            trailing: const Icon(Icons.chevron_right),
            onTap: onEdit,
          ),
          const Divider(height: 0),
          ListTile(
            leading: const Icon(Icons.place_outlined, color: Colors.green),
            title: const Text('Delivery Address'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => ScaffoldMessenger.of(context)
                .showSnackBar(const SnackBar(content: Text('Delivery Address (demo)'))),
          ),
          const Divider(height: 0),
          ListTile(
            leading: const Icon(Icons.credit_card, color: Colors.purple),
            title: const Text('Payment Methods'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => ScaffoldMessenger.of(context)
                .showSnackBar(const SnackBar(content: Text('Payment Methods (demo)'))),
          ),
          const Divider(height: 0),
          ListTile(
            leading: Icon(Icons.logout, color: Colors.red),
            title: Text(isGuest ? 'Exit Guest Mode' : 'Sign out',
                style: const TextStyle(color: Colors.red)),
            trailing: const Icon(Icons.chevron_right, color: Colors.red),
            onTap: onSignOut,
          ),
        ],
      ),
    );
  }
}