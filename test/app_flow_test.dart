import 'package:dastar_khaw_1/features/welcome/welcome_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'support/app.dart';

void main() {
  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await settle(tester);
  }

  testWidgets('first launch: welcome, then guest reaches Home', (tester) async {
    await pumpApp(tester, entered: false);
    expect(find.byType(WelcomeScreen), findsOneWidget);
    await tap(tester, find.text('Continue as Guest'));
    expect(find.text('Student Wallet'), findsOneWidget);
    expect(find.text('PKR 10,000'), findsOneWidget);
  });

  testWidgets('subscribe, then orders and schedule update', (tester) async {
    await pumpApp(tester);
    await tap(tester, find.text('Saving Weekly Plan'));
    await tap(tester, find.textContaining('Subscribe ('));
    expect(find.text('PKR 7,800'), findsOneWidget);

    await tap(tester, find.text('Orders'));
    // Newest first.
    final newest = find.text('Sun, 14 Dec • Dinner');
    expect(newest, findsOneWidget);
    await tap(tester, newest);
    expect(find.text('Delivery by'), findsOneWidget);

    await tap(tester, find.text('Schedule'));
    expect(find.text('No meal plan yet'), findsNothing);
  });

  testWidgets('build a custom plan in the editor', (tester) async {
    await pumpApp(tester);
    await tap(tester, find.text('New Plan'));
    await tap(tester, find.text('None').first);
    await tap(tester, find.text('Aloo Bun (PKR 100)').last);
    expect(find.text('1 meal • PKR 100'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Confirm Plan'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tap(tester, find.text('Confirm Plan'));
    expect(find.text('PKR 9,900'), findsOneWidget);
  });

  testWidgets('a page opened by URL can be subscribed and left',
      (tester) async {
    await pumpApp(tester);
    GoRouter.of(tester.element(find.text('Student Wallet')))
        .go('/packages/saving');
    await settle(tester);
    await tap(tester, find.textContaining('Subscribe ('));
    expect(find.text('Student Wallet'), findsOneWidget);

    GoRouter.of(tester.element(find.text('Student Wallet'))).go('/menu');
    await settle(tester);
    await tap(tester, find.byType(BackButton));
    expect(find.text('Student Wallet'), findsOneWidget);
  });

  testWidgets('theme choice is applied', (tester) async {
    await pumpApp(tester);
    await tap(tester, find.text('Profile'));
    await tap(tester, find.text('Dark'));
    expect(
      Theme.of(tester.element(find.text('Appearance'))).brightness,
      Brightness.dark,
    );
  });
}
