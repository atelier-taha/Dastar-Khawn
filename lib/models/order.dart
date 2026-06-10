/// Order model: a placed order for a specific date.
class OrderModel {
  final String id;
  final String uid;
  final DateTime date; // delivery/meal date
  final List<String> itemIds;
  final int totalCents;
  final String status; // 'pending'|'confirmed'|'delivered'|'cancelled'
  final DateTime? createdAt;

  const OrderModel({
    required this.id,
    required this.uid,
    required this.date,
    required this.itemIds,
    required this.totalCents,
    required this.status,
    this.createdAt,
  });

  bool get isDelivered => status.toLowerCase() == 'delivered';
  bool get isPending => status.toLowerCase() == 'pending';

  OrderModel copyWith({
    String? id,
    String? uid,
    DateTime? date,
    List<String>? itemIds,
    int? totalCents,
    String? status,
    DateTime? createdAt,
  }) {
    return OrderModel(
      id: id ?? this.id,
      uid: uid ?? this.uid,
      date: date ?? this.date,
      itemIds: itemIds ?? this.itemIds,
      totalCents: totalCents ?? this.totalCents,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'uid': uid,
      'date': date.millisecondsSinceEpoch,
      'itemIds': itemIds,
      'totalCents': totalCents,
      'status': status,
      'createdAt': createdAt?.millisecondsSinceEpoch,
    };
  }

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    return OrderModel(
      id: map['id'] as String,
      uid: map['uid'] as String,
      date: DateTime.fromMillisecondsSinceEpoch(map['date'] as int),
      itemIds: (map['itemIds'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      totalCents: (map['totalCents'] as num).toInt(),
      status: map['status'] as String,
      createdAt: map['createdAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int)
          : null,
    );
  }

  @override
  String toString() =>
      'OrderModel(id: $id, uid: $uid, date: $date, items: ${itemIds.length}, totalCents: $totalCents, status: $status)';
}