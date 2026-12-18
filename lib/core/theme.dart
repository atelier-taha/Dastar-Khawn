import 'package:flutter/material.dart';

/// Brand and status colors that a [ColorScheme] has no slot for.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.success,
    required this.danger,
    required this.info,
    required this.pending,
    required this.headerStart,
    required this.headerEnd,
    required this.onHeader,
  });

  static const light = AppColors(
    success: Color(0xFF1B6E20),
    danger: Color(0xFFB71C1C),
    info: Color(0xFF0D47A1),
    pending: Color(0xFF8A4B00),
    headerStart: Color(0xFFF59E0B),
    headerEnd: Color(0xFFFBBF24),
    onHeader: Color(0xFF1E293B),
  );

  static const dark = AppColors(
    success: Color(0xFF81C784),
    danger: Color(0xFFEF9A9A),
    info: Color(0xFF90CAF9),
    pending: Color(0xFFFCD34D),
    headerStart: Color(0xFF4A3305),
    headerEnd: Color(0xFF332403),
    onHeader: Color(0xFFFFF3D6),
  );

  final Color success;
  final Color danger;
  final Color info;
  final Color pending;
  final Color headerStart;
  final Color headerEnd;
  final Color onHeader;

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      success: Color.lerp(success, other.success, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      info: Color.lerp(info, other.info, t)!,
      pending: Color.lerp(pending, other.pending, t)!,
      headerStart: Color.lerp(headerStart, other.headerStart, t)!,
      headerEnd: Color.lerp(headerEnd, other.headerEnd, t)!,
      onHeader: Color.lerp(onHeader, other.onHeader, t)!,
    );
  }
}

extension AppThemeContext on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;
  AppColors get brand => Theme.of(this).extension<AppColors>()!;
}

abstract final class AppTheme {
  static const _seed = Color(0xFFF59E0B);
  static const _radius = 12.0;

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isLight = brightness == Brightness.light;
    final scheme =
        ColorScheme.fromSeed(seedColor: _seed, brightness: brightness).copyWith(
      // Text-safe amber on light; the bright brand amber is used for fills.
      primary: isLight ? const Color(0xFF8A4B00) : const Color(0xFFFCD34D),
      onPrimary: isLight ? Colors.white : const Color(0xFF3A2500),
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(_radius),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor:
          isLight ? const Color(0xFFF8FAFC) : scheme.surface,
      appBarTheme: const AppBarTheme(centerTitle: true),
      cardTheme: CardThemeData(
        margin: EdgeInsets.zero,
        elevation: 0,
        color: isLight ? Colors.white : scheme.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_radius),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: _seed,
          foregroundColor: const Color(0xFF1E1300),
          minimumSize: const Size(64, 48),
          shape: shape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: shape,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
      extensions: [isLight ? AppColors.light : AppColors.dark],
    );
  }
}
