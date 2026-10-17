import 'package:flutter/material.dart';

/// Central place for fixed brand colors and semantic colors.
/// Use these in widgets when you need a specific color,
/// otherwise prefer Theme.of(context).colorScheme.
class AppColors {
  // Brand Yellow
  static const seed = Color(0xFFF59E0B); // Vibrant Golden Yellow
  static const primaryYellow = Color(0xFFF59E0B);
  static const primaryYellowDark = Color(0xFFD97706); // Dark amber for icons/text
  static const lightYellow = Color(0xFFFEF3C7); // Soft light yellow for boxes/containers
  static const accent = Color(0xFFFBBF24); // Bright Yellow accent

  // Semantic
  static const success = Color(0xFF2E7D32);
  static const warning = Color(0xFFF9A825);
  static const danger = Color(0xFFC62828);

  // Neutrals (optional direct usage)
  static const black = Color(0xFF121212);
  static const white = Color(0xFFFFFFFF);
}