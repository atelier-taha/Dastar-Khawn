import 'package:shared_preferences/shared_preferences.dart';

/// Simple session helper to persist guest mode.
class Session {
  static const _kGuestKey = 'guest_mode_enabled';

  static Future<bool> isGuest() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kGuestKey) ?? false;
    }

  static Future<void> setGuest(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kGuestKey, value);
  }
}