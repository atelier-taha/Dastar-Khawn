import 'package:flutter/material.dart';

class WeeklyPlannerScreen extends StatefulWidget {
  static const routeName = '/planner';
  const WeeklyPlannerScreen({super.key});

  @override
  State<WeeklyPlannerScreen> createState() => _WeeklyPlannerScreenState();
}

class _WeeklyPlannerScreenState extends State<WeeklyPlannerScreen> {
  final _days = const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  final Map<String, List<String>> _selections = {};

  void _addItem(String day) async {
    final item = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        final sample = const [
          'Chicken Biryani',
          'Daal Tadka',
          'Chicken Karahi',
          'Kheer',
        ];
        return ListView(
          children: [
            const ListTile(title: Text('Select item')),
            for (final s in sample)
              ListTile(
                leading: const Icon(Icons.fastfood),
                title: Text(s),
                onTap: () => Navigator.pop(context, s),
              ),
          ],
        );
      },
    );
    if (item != null) {
      setState(() {
        _selections.putIfAbsent(day, () => []);
        _selections[day]!.add(item);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        const Text('Build your weekly menu',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: _days.map((d) {
            final items = _selections[d] ?? [];
            return SizedBox(
              width: 160,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Text(d, style: const TextStyle(fontWeight: FontWeight.bold)),
                          const Spacer(),
                          IconButton(
                            onPressed: () => _addItem(d),
                            icon: const Icon(Icons.add),
                            tooltip: 'Add item',
                          ),
                        ],
                      ),
                      if (items.isEmpty)
                        const Padding(
                          padding: EdgeInsets.only(top: 8.0),
                          child: Text('No items yet', style: TextStyle(color: Colors.grey)),
                        ),
                      for (final it in items)
                        ListTile(
                          dense: true,
                          leading: const Icon(Icons.fastfood, size: 20),
                          title: Text(it),
                          trailing: IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () => setState(() => items.remove(it)),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: () {
            // TODO: Save to Firestore later
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Weekly plan saved (local demo)')),
            );
          },
          icon: const Icon(Icons.save),
          label: const Text('Save Plan'),
        ),
      ],
    );
  }
}