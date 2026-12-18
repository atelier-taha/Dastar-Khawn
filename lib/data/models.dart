/// Domain models. All money is in whole rupees.
library;

const weekDays = <String>['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// Monday 00:00 of the week containing [d].
DateTime mondayOf(DateTime d) =>
    DateTime(d.year, d.month, d.day - (d.weekday - DateTime.monday));

enum MealType { breakfast, dinner }

class MenuItem {
  const MenuItem({
    required this.id,
    required this.name,
    required this.priceRs,
    required this.calories,
    required this.imageUrl,
    required this.veg,
    required this.type,
  });

  final String id;
  final String name;
  final int priceRs;
  final int calories;
  final String imageUrl;
  final bool veg;
  final MealType type;
}

class DayPlan {
  const DayPlan({this.breakfastId, this.dinnerId});

  factory DayPlan.fromMap(Map<String, Object?> map) => DayPlan(
        breakfastId: map['breakfastId'] as String?,
        dinnerId: map['dinnerId'] as String?,
      );

  final String? breakfastId;
  final String? dinnerId;

  bool get isEmpty => breakfastId == null && dinnerId == null;

  Map<String, Object?> toMap() =>
      {'breakfastId': breakfastId, 'dinnerId': dinnerId};
}

class WeeklyPlan {
  const WeeklyPlan({
    required this.weekStart,
    required this.days,
    this.breakfastHour,
    this.dinnerHour,
  });

  factory WeeklyPlan.fromMap(Map<String, Object?> map) {
    final days = map['days']! as Map;
    return WeeklyPlan(
      weekStart: DateTime.fromMillisecondsSinceEpoch(map['weekStart']! as int),
      days: {
        for (final d in weekDays)
          d: days[d] == null
              ? const DayPlan()
              : DayPlan.fromMap((days[d] as Map).cast<String, Object?>()),
      },
      breakfastHour: map['breakfastHour'] as int?,
      dinnerHour: map['dinnerHour'] as int?,
    );
  }

  final DateTime weekStart;
  final Map<String, DayPlan> days;
  final int? breakfastHour;
  final int? dinnerHour;

  DayPlan day(String d) => days[d] ?? const DayPlan();

  Map<String, Object?> toMap() => {
        'weekStart': weekStart.millisecondsSinceEpoch,
        'days': {for (final e in days.entries) e.key: e.value.toMap()},
        'breakfastHour': breakfastHour,
        'dinnerHour': dinnerHour,
      };
}

enum OrderStatus { pending, today, delivered }

/// One meal to deliver. Generated when a plan is confirmed.
class Order {
  const Order({
    required this.id,
    required this.weekStart,
    required this.type,
    required this.itemId,
    required this.totalRs,
    required this.deliverAt,
  });

  factory Order.fromMap(Map<String, Object?> m) => Order(
        id: m['id']! as String,
        weekStart: DateTime.fromMillisecondsSinceEpoch(m['weekStart']! as int),
        type: MealType.values.byName(m['type']! as String),
        itemId: m['itemId']! as String,
        totalRs: m['totalRs']! as int,
        deliverAt: DateTime.fromMillisecondsSinceEpoch(m['deliverAt']! as int),
      );

  final String id;
  final DateTime weekStart;
  final MealType type;
  final String itemId;
  final int totalRs;
  final DateTime deliverAt;

  bool isDelivered(DateTime now) => !now.isBefore(deliverAt);

  OrderStatus statusAt(DateTime now) {
    if (isDelivered(now)) return OrderStatus.delivered;
    final sameDay = now.year == deliverAt.year &&
        now.month == deliverAt.month &&
        now.day == deliverAt.day;
    return sameDay ? OrderStatus.today : OrderStatus.pending;
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'weekStart': weekStart.millisecondsSinceEpoch,
        'type': type.name,
        'itemId': itemId,
        'totalRs': totalRs,
        'deliverAt': deliverAt.millisecondsSinceEpoch,
      };
}

/// Derived from the starting funds and the orders, never stored.
class Wallet {
  const Wallet({
    required this.availableRs,
    required this.reservedRs,
    required this.spentRs,
    required this.deliveredMeals,
    required this.pendingMeals,
  });

  factory Wallet.from(int fundsRs, Iterable<Order> orders, DateTime now) {
    var spent = 0, reserved = 0, done = 0, pending = 0;
    for (final o in orders) {
      if (o.isDelivered(now)) {
        spent += o.totalRs;
        done++;
      } else {
        reserved += o.totalRs;
        pending++;
      }
    }
    return Wallet(
      availableRs: fundsRs - spent - reserved,
      reservedRs: reserved,
      spentRs: spent,
      deliveredMeals: done,
      pendingMeals: pending,
    );
  }

  final int availableRs;
  final int reservedRs;
  final int spentRs;
  final int deliveredMeals;
  final int pendingMeals;
}

class Profile {
  const Profile({
    this.name = 'Guest',
    this.studentId = '',
    this.email = '',
    this.hostelName = '',
    this.phone = '',
  });

  factory Profile.fromMap(Map<String, Object?> m) => Profile(
        name: m['name'] as String? ?? 'Guest',
        studentId: m['studentId'] as String? ?? '',
        email: m['email'] as String? ?? '',
        hostelName: m['hostelName'] as String? ?? '',
        phone: m['phone'] as String? ?? '',
      );

  final String name;
  final String studentId;
  final String email;
  final String hostelName;
  final String phone;

  Map<String, Object?> toMap() => {
        'name': name,
        'studentId': studentId,
        'email': email,
        'hostelName': hostelName,
        'phone': phone,
      };
}
