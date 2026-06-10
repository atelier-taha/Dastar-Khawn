import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class GuestProfile {
  final String name;
  final String studentId;
  final String email;
  final String hostelName;
  final String phone;

  const GuestProfile({
    this.name = 'Guest',
    this.studentId = '',
    this.email = '',
    this.hostelName = '',
    this.phone = '',
  });

  GuestProfile copyWith({
    String? name,
    String? studentId,
    String? email,
    String? hostelName,
    String? phone,
  }) {
    return GuestProfile(
      name: name ?? this.name,
      studentId: studentId ?? this.studentId,
      email: email ?? this.email,
      hostelName: hostelName ?? this.hostelName,
      phone: phone ?? this.phone,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'studentId': studentId,
        'email': email,
        'hostelName': hostelName,
        'phone': phone,
      };

  factory GuestProfile.fromMap(Map<String, dynamic>? map) {
    if (map == null) return const GuestProfile();
    return GuestProfile(
      name: (map['name'] ?? 'Guest') as String,
      studentId: (map['studentId'] ?? '') as String,
      email: (map['email'] ?? '') as String,
      hostelName: (map['hostelName'] ?? '') as String,
      phone: (map['phone'] ?? '') as String,
    );
  }
}

class GuestProfileStore {
  static const _key = 'guest_profile_v1';

  static Future<GuestProfile> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return const GuestProfile();
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return GuestProfile.fromMap(map);
    } catch (_) {
      return const GuestProfile();
    }
  }

  static Future<void> save(GuestProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(profile.toMap()));
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}