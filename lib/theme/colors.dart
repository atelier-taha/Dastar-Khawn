import 'package:flutter/material.dart';

/// Central place for fixed brand colors and semantic colors.
/// Use these in widgets when you need a specific color,
/// otherwise prefer Theme.of(context).colorScheme.
class AppColors {
  // Brand
  static const seed = Color(0xFF00897B); // Teal-ish
  static const accent = Color(0xFFEF6C00); // Orange accent

  // Semantic
  static const success = Color(0xFF2E7D32);
  static const warning = Color(0xFFF9A825);
  static const danger = Color(0xFFC62828);

  // Neutrals (optional direct usage)
  static const black = Color(0xFF121212);
  static const white = Color(0xFFFFFFFF);
}