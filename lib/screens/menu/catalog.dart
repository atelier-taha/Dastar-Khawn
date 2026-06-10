/// Centralized menu catalog for breakfast and dinner options.
/// Each item has id, name, price, calories, image, veg flag, and category.
class MenuItem {
  final String id;
  final String name;
  final int priceCents; // PKR (e.g., 15000 => PKR 150)
  final int calories;
  final String imageUrl;
  final bool veg;
  final String category; // 'breakfast' or 'dinner'

  const MenuItem({
    required this.id,
    required this.name,
    required this.priceCents,
    required this.calories,
    required this.imageUrl,
    required this.veg,
    required this.category,
  });
}

/// Breakfast catalog
const List<MenuItem> breakfastMenu = [
  MenuItem(
    id: 'bf_paneer_paratha',
    name: 'Paneer Paratha',
    priceCents: 18000,
    calories: 310,
    imageUrl: 'https://picsum.photos/seed/bf_paratha/400/300',
    veg: true,
    category: 'breakfast',
  ),
  MenuItem(
    id: 'bf_anda_omelette',
    name: 'Anda Omelette',
    priceCents: 12000,
    calories: 220,
    imageUrl: 'https://picsum.photos/seed/bf_omelette/400/300',
    veg: false,
    category: 'breakfast',
  ),
  MenuItem(
    id: 'bf_chana_puri',
    name: 'Chana Puri',
    priceCents: 16000,
    calories: 340,
    imageUrl: 'https://picsum.photos/seed/bf_chana/400/300',
    veg: true,
    category: 'breakfast',
  ),
  MenuItem(
    id: 'bf_alo_bun',
    name: 'Aloo Bun',
    priceCents: 10000,
    calories: 200,
    imageUrl: 'https://picsum.photos/seed/bf_bun/400/300',
    veg: true,
    category: 'breakfast',
  ),
  MenuItem(
    id: 'bf_suji_halwa_puri',
    name: 'Suji Halwa + Puri',
    priceCents: 17000,
    calories: 380,
    imageUrl: 'https://picsum.photos/seed/bf_halwa_puri/400/300',
    veg: true,
    category: 'breakfast',
  ),
  MenuItem(
    id: 'bf_chicken_sandwich',
    name: 'Chicken Sandwich',
    priceCents: 15000,
    calories: 260,
    imageUrl: 'https://picsum.photos/seed/bf_sandwich/400/300',
    veg: false,
    category: 'breakfast',
  ),
];

/// Dinner catalog
const List<MenuItem> dinnerMenu = [
  MenuItem(
    id: 'dn_paneer_tikka',
    name: 'Paneer Tikka',
    priceCents: 25000,
    calories: 280,
    imageUrl: 'https://picsum.photos/seed/dn_paneer_tikka/800/500',
    veg: true,
    category: 'dinner',
  ),
  MenuItem(
    id: 'dn_chicken_pulao',
    name: 'Chicken Pulao',
    priceCents: 22000,
    calories: 350,
    imageUrl: 'https://picsum.photos/seed/dn_pulao/800/500',
    veg: false,
    category: 'dinner',
  ),
  MenuItem(
    id: 'dn_anda_kofta',
    name: 'Anda Kofta',
    priceCents: 20000,
    calories: 310,
    imageUrl: 'https://picsum.photos/seed/dn_kofta/800/500',
    veg: false,
    category: 'dinner',
  ),
  MenuItem(
    id: 'dn_daal_chawal',
    name: 'Daal Chawal',
    priceCents: 18000,
    calories: 290,
    imageUrl: 'https://picsum.photos/seed/dn_daal/800/500',
    veg: true,
    category: 'dinner',
  ),
  MenuItem(
    id: 'dn_aloo_keema',
    name: 'Aloo Keema',
    priceCents: 21000,
    calories: 330,
    imageUrl: 'https://picsum.photos/seed/dn_keema/800/500',
    veg: false,
    category: 'dinner',
  ),
  MenuItem(
    id: 'dn_chana_masala',
    name: 'Chana Masala',
    priceCents: 19000,
    calories: 300,
    imageUrl: 'https://picsum.photos/seed/dn_chana/800/500',
    veg: true,
    category: 'dinner',
  ),
];

/// Index helpers
class Catalog {
  static final Map<String, MenuItem> _byId = {
    for (final i in breakfastMenu) i.id: i,
    for (final i in dinnerMenu) i.id: i,
  };

  static MenuItem? byId(String? id) => id == null ? null : _byId[id];

  static List<MenuItem> byCategory(String category) {
    switch (category) {
      case 'breakfast':
        return breakfastMenu;
      case 'dinner':
        return dinnerMenu;
      default:
        return [...breakfastMenu, ...dinnerMenu];
    }
  }
}