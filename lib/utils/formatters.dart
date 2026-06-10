import 'package:intl/intl.dart';
import 'constants.dart';

/// Common text/number formatting helpers.
class FM {
  /// Formats a number to PKR currency with thousands separators.
  /// Example: FM.pkr(350) -> 'PKR 350'
  static String pkr(num amount) {
    try {
      final nf = NumberFormat.currency(locale: 'en_PK', symbol: AppStrings.currency, decimalDigits: 0);
      return nf.format(amount);
    } catch (_) {
      final nf = NumberFormat('#,##0');
      return '${AppStrings.currency} ${nf.format(amount)}';
    }
  }

  /// Shortens large numbers: 1,500 -> 1.5K, 2,000,000 -> 2M
  static String shortNumber(num n) {
    if (n.abs() >= 1000000000) {
      return '${(n / 1000000000).toStringAsFixed(1)}B';
    } else if (n.abs() >= 1000000) {
      return '${(n / 1000000).toStringAsFixed(1)}M';
    } else if (n.abs() >= 1000) {
      return '${(n / 1000).toStringAsFixed(1)}K';
    }
    return NumberFormat('#,##0').format(n);
  }

  /// Title-case a string: 'chicken biryani' -> 'Chicken Biryani'
  static String titleCase(String s) {
    if (s.trim().isEmpty) return s;
    return s
        .split(RegExp(r'\s+'))
        .map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1).toLowerCase())
        .join(' ');
  }
}