/// MenuItem model: represents a dish or meal item in the menu catalog.
class MenuItem {
  final String id;
  final String name;
  final int priceCents; // PKR in cents (e.g., 15000 => PKR 150)
  final int calories;
  final String imageUrl;
  final bool veg;
  final String category; // 'breakfast', 'dinner', 'lunch', etc.

  const MenuItem({
    required this.id,
    required this.name,
    required this.priceCents,
    required this.calories,
    required this.imageUrl,
    required this.veg,
    required this.category,
  });

  /// Price in whole PKR currency units
  double get priceRs => priceCents / 100.0;

  MenuItem copyWith({
    String? id,
    String? name,
    int? priceCents,
    int? calories,
    String? imageUrl,
    bool? veg,
    String? category,
  }) {
    return MenuItem(
      id: id ?? this.id,
      name: name ?? this.name,
      priceCents: priceCents ?? this.priceCents,
      calories: calories ?? this.calories,
      imageUrl: imageUrl ?? this.imageUrl,
      veg: veg ?? this.veg,
      category: category ?? this.category,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'priceCents': priceCents,
      'calories': calories,
      'imageUrl': imageUrl,
      'veg': veg,
      'category': category,
    };
  }

  factory MenuItem.fromMap(Map<String, dynamic> map) {
    return MenuItem(
      id: map['id'] as String,
      name: map['name'] as String,
      priceCents: (map['priceCents'] as num).toInt(),
      calories: (map['calories'] as num?)?.toInt() ?? 0,
      imageUrl: (map['imageUrl'] as String?) ?? '',
      veg: (map['veg'] as bool?) ?? false,
      category: (map['category'] as String?) ?? 'general',
    );
  }

  @override
  String toString() =>
      'MenuItem(id: $id, name: $name, priceCents: $priceCents, calories: $calories, veg: $veg, category: $category)';
}