import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WalletOrders {
  final int availableRs;
  final int reservedRs;
  final int completedOrders;
  final int pendingOrders;

  const WalletOrders({
    required this.availableRs,
    required this.reservedRs,
    required this.completedOrders,
    required this.pendingOrders,
  });

  WalletOrders copyWith({
    int? availableRs,
    int? reservedRs,
    int? completedOrders,
    int? pendingOrders,
  }) {
    return WalletOrders(
      availableRs: availableRs ?? this.availableRs,
      reservedRs: reservedRs ?? this.reservedRs,
      completedOrders: completedOrders ?? this.completedOrders,
      pendingOrders: pendingOrders ?? this.pendingOrders,
    );
  }

  Map<String, dynamic> toMap() => {
        'availableRs': availableRs,
        'reservedRs': reservedRs,
        'completedOrders': completedOrders,
        'pendingOrders': pendingOrders,
      };

  factory WalletOrders.fromMap(Map<String, dynamic>? map) {
    if (map == null) {
      // Defaults: available 10k, counters 0
      return const WalletOrders(
        availableRs: 10000,
        reservedRs: 0,
        completedOrders: 0,
        pendingOrders: 0,
      );
    }
    return WalletOrders(
      availableRs: (map['availableRs'] ?? 10000) as int,
      reservedRs: (map['reservedRs'] ?? 0) as int,
      completedOrders: (map['completedOrders'] ?? 0) as int,
      pendingOrders: (map['pendingOrders'] ?? 0) as int,
    );
  }
}

class WalletOrdersStore {
  static const _key = 'wallet_orders_v1';

  // Notifier to trigger UI refreshes when state changes
  static final ValueNotifier<int> version = ValueNotifier<int>(0);

  static Future<WalletOrders> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return WalletOrders.fromMap(null);
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return WalletOrders.fromMap(map);
    } catch (_) {
      return WalletOrders.fromMap(null);
    }
  }

  static Future<void> _save(WalletOrders state) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(state.toMap()));
    version.value++; // bump to notify listeners
  }

  static Future<void> addMoney(int amountRs) async {
    final s = await load();
    await _save(s.copyWith(availableRs: s.availableRs + amountRs));
  }

  /// Reserve [amountRs] for a plan and increment pending by [mealsCount].
  /// - available decreases (not below 0)
  /// - reserved increases by amountRs
  /// - pending increases by mealsCount
  static Future<void> applyPlanReservation({
    required int amountRs,
    required int mealsCount,
  }) async {
    final s = await load();
    final newAvailable = s.availableRs - amountRs;
    final clampedAvailable = newAvailable < 0 ? 0 : newAvailable;
    final updated = s.copyWith(
      availableRs: clampedAvailable,
      reservedRs: s.reservedRs + amountRs,
      pendingOrders: s.pendingOrders + mealsCount,
    );
    await _save(updated);
  }

  /// Optional: settle some pending orders into completed and release reserved money.
  static Future<void> settle({
    required int mealsToComplete,
    required int amountRsToRelease,
  }) async {
    final s = await load();
    final newPending = s.pendingOrders - mealsToComplete;
    final newReserved = s.reservedRs - amountRsToRelease;
    final updated = s.copyWith(
      pendingOrders: newPending < 0 ? 0 : newPending,
      completedOrders: s.completedOrders + (mealsToComplete < 0 ? 0 : mealsToComplete),
      reservedRs: newReserved < 0 ? 0 : newReserved,
    );
    await _save(updated);
  }

  static Future<void> reset() async {
    await _save(WalletOrders.fromMap(null));
  }
}