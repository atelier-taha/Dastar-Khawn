import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/app.dart';

/// Tap target size, labels and text contrast on the main tabs, in both themes,
/// at phone and tablet sizes. Overflows fail these tests too.
void main() {
  const sizes = {'phone': Size(390, 844), 'tablet': Size(1024, 768)};

  for (final theme in ['light', 'dark']) {
    for (final MapEntry(key: device, value: size) in sizes.entries) {
      testWidgets('$theme $device', (tester) async {
        final semantics = tester.ensureSemantics();
        await pumpApp(tester,
            themeMode: theme, size: size, withPlan: true, hour: 9);

        Future<void> check() async {
          await settle(tester);
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        }

        Future<void> open(Finder finder) async {
          await tester.ensureVisible(finder);
          await tester.pumpAndSettle();
          await tester.tap(finder);
          await check();
        }

        for (final tab in ['Home', 'Orders', 'Schedule', 'Profile']) {
          await open(find.text(tab).last);
        }
        await open(find.text('Home').last);
        await open(find.text('Explore full menu'));
        await open(find.text('Paneer Paratha'));
        await open(find.text('Plan My Week'));
        semantics.dispose();
      });
    }
  }
}
