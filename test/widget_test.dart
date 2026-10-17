import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dastar_khaw_1/main.dart';
import 'package:dastar_khaw_1/screens/auth/profile_screen.dart';
import 'package:dastar_khaw_1/screens/home/home_screen.dart';
import 'package:dastar_khaw_1/theme/app_theme.dart';

void main() {
  testWidgets('App smoke test - mounts DastarKhawnApp cleanly', (WidgetTester tester) async {
    await tester.pumpWidget(const DastarKhawnApp());
    expect(find.byType(DastarKhawnApp), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump();
  });

  testWidgets('HomeScreen mounts cleanly', (WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light(),
      home: const HomeScreen(),
    ));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('ProfileScreen mounts cleanly with no ListTile assertions', (WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light(),
      home: const Scaffold(body: ProfileScreen()),
    ));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  });
}
