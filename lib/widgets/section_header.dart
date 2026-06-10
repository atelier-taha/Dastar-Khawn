import 'package:flutter/material.dart';

/// Simple section header with optional trailing action.
class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final text = Text(
      title,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
    );

    if (actionLabel == null || onAction == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: text,
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Row(
        children: [
          text,
          const Spacer(),
          TextButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ),
    );
  }
}