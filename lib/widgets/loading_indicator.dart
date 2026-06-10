import 'package:flutter/material.dart';

/// Centered loading indicator with optional label.
class LoadingIndicator extends StatelessWidget {
  final String? label;
  final EdgeInsets padding;

  const LoadingIndicator({super.key, this.label, this.padding = const EdgeInsets.all(24)});

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[
      const SizedBox(height: 8),
      const CircularProgressIndicator(),
    ];
    if (label != null) {
      children.insert(
        0,
        Text(label!, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
      );
    }
    return Padding(
      padding: padding,
      child: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: children),
      ),
    );
  }
}