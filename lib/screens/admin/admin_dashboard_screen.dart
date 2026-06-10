import 'package:flutter/material.dart';
import 'edit_menu_item_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  static const routeName = '/admin';
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tiles = [
      _Tile('Manage Menu Items', Icons.edit, () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const EditMenuItemScreen()),
        );
      }),
      _Tile('Orders Overview', Icons.receipt_long, () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('TODO: Implement orders overview')),
        );
      }),
      _Tile('Send Announcement', Icons.campaign, () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('TODO: Implement announcements')),
        );
      }),
    ];

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        const Text('Admin Dashboard',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        for (final t in tiles)
          Card(
            child: ListTile(
              leading: Icon(t.icon),
              title: Text(t.title),
              trailing: const Icon(Icons.chevron_right),
              onTap: t.onTap,
            ),
          ),
      ],
    );
  }
}

class _Tile {
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  _Tile(this.title, this.icon, this.onTap);
}