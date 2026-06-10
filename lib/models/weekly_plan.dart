/// WeeklyPlan: user's selections for a week.
/// Map selections: { 'Mon': ['itemId1','itemId2'], ..., 'Sun': [...] }
class WeeklyPlan {
  final String id; // suggested: "${uid}_${isoWeek}"
  final String uid;
  final DateTime weekStart; // start of week (midnight)
  final Map<String, List<String>> selections;
  final String? notes;
  final DateTime? createdAt;

  const WeeklyPlan({
    required this.id,
    required this.uid,
    required this.weekStart,
    required this.selections,
    this.notes,
    this.createdAt,
  });

  WeeklyPlan copyWith({
    String? id,
    String? uid,
    DateTime? weekStart,
    Map<String, List<String>>? selections,
    String? notes,
    DateTime? createdAt,
  }) {
    return WeeklyPlan(
      id: id ?? this.id,
      uid: uid ?? this.uid,
      weekStart: weekStart ?? this.weekStart,
      selections: selections ?? this.selections,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'uid': uid,
      'weekStart': weekStart.millisecondsSinceEpoch,
      'selections': selections,
      'notes': notes,
      'createdAt': createdAt?.millisecondsSinceEpoch,
    };
  }

  factory WeeklyPlan.fromMap(Map<String, dynamic> map) {
    final rawSel = (map['selections'] as Map?) ?? {};
    final parsedSel = <String, List<String>>{};
    for (final entry in rawSel.entries) {
      parsedSel[entry.key.toString()] =
          (entry.value as List?)?.map((e) => e.toString()).toList() ?? <String>[];
    }

    return WeeklyPlan(
      id: map['id'] as String,
      uid: map['uid'] as String,
      weekStart: DateTime.fromMillisecondsSinceEpoch(map['weekStart'] as int),
      selections: parsedSel,
      notes: map['notes'] as String?,
      createdAt: map['createdAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int)
          : null,
    );
  }

  /// Helper to create an empty plan for a given week.
  factory WeeklyPlan.empty({
    required String uid,
    required DateTime weekStart,
  }) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final selections = {for (final d in days) d: <String>[]};
    final id = '$uid${weekStart.millisecondsSinceEpoch}';
    return WeeklyPlan(
      id: id,
      uid: uid,
      weekStart: weekStart,
      selections: selections,
      createdAt: DateTime.now(),
    );
  }

  @override
  String toString() =>
      'WeeklyPlan(id: $id, uid: $uid, weekStart: $weekStart, selections: ${selections.keys})';
}