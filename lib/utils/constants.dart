/// App-wide constants, roles, statuses, and Firestore collection names.
library;

class AppStrings {
  static const appName = 'Dastar Khawn';
  static const currency = 'PKR';
}

class Roles {
  static const user = 'user';
  static const admin = 'admin';
}

class OrderStatus {
  static const pending = 'pending';
  static const confirmed = 'confirmed';
  static const delivered = 'delivered';
  static const cancelled = 'cancelled';
}

class FirestorePaths {
  static const users = 'users';
  static const menus = 'menus';
  static const weeklyPlans = 'weeklyPlans';
  static const orders = 'orders';
  static const notificationsTokens = 'notificationTokens';
}

class AppDays {
  static const daysShort = <String>['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const daysFull = <String>[
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday'
  ];
}

class AppDurations {
  static const splashDelay = Duration(milliseconds: 900);
  static const networkTimeout = Duration(seconds: 20);
}

class Categories {
  static const rice = 'Rice';
  static const veg = 'Veg';
  static const curry = 'Curry';
  static const dessert = 'Dessert';
}

class Assets {
  static const placeholderImage = 'assets/images/placeholder.png';
}