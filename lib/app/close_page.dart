import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'router.dart';

/// Leaves a full-screen page. A page opened by URL has nothing underneath it,
/// so that case goes Home instead.
void closePage(BuildContext context) =>
    context.canPop() ? context.pop() : context.go(Routes.home);

class PageBackButton extends StatelessWidget {
  const PageBackButton({super.key});

  @override
  Widget build(BuildContext context) =>
      BackButton(onPressed: () => closePage(context));
}
