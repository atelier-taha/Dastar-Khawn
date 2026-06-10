/// Simple form validators.
library;

class Validators {
  static String? required(String? value) {
    if (value == null || value.trim().isEmpty) return 'Required';
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Required';
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim());
    return ok ? null : 'Invalid email';
  }

  static String? price(String? value) {
    if (value == null || value.trim().isEmpty) return 'Required';
    final v = num.tryParse(value);
    if (v == null || v <= 0) return 'Enter a valid amount';
    return null;
  }
}