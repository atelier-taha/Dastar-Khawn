import 'package:flutter/material.dart';
import 'weekly_types.dart';

class WeeklyPlanOptionScreen extends StatelessWidget {
  static const routeName = '/weekly-plan';
  final WeeklyPlanType? type;

  const WeeklyPlanOptionScreen({super.key, this.type});

  String _title(WeeklyPlanType t) {
    switch (t) {
      case WeeklyPlanType.premium:
        return 'Premium Weekly Plan';
      case WeeklyPlanType.value:
        return 'Value Weekly Plan';
      case WeeklyPlanType.saving:
        return 'Saving Weekly Plan';
      case WeeklyPlanType.custom:
        return 'Custom Weekly Plan';
    }
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final planType = type ?? (args is WeeklyPlanArgs ? args.type : WeeklyPlanType.value);

    return Scaffold(
      appBar: AppBar(title: Text(_title(planType))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          Text('This page will be designed next.', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          SizedBox(height: 8),
          Text('Show weekly schedule, meals per day, subscribe/customize, etc.'),
          SizedBox(height: 16),
          Placeholder(fallbackHeight: 200),
        ],
      ),
    );
  }
}