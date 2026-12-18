/// The bundled menu and fixed-price plan packages.
library;

import 'models.dart';

/// Breakfast catalog
const breakfastMenu = [
  MenuItem(
    id: 'bf_paneer_paratha',
    name: 'Paneer Paratha',
    priceRs: 180,
    calories: 310,
    imageUrl: 'https://picsum.photos/seed/bf_paratha/400/300',
    veg: true,
    type: MealType.breakfast,
  ),
  MenuItem(
    id: 'bf_anda_omelette',
    name: 'Anda Omelette',
    priceRs: 120,
    calories: 220,
    imageUrl: 'https://picsum.photos/seed/bf_omelette/400/300',
    veg: false,
    type: MealType.breakfast,
  ),
  MenuItem(
    id: 'bf_chana_puri',
    name: 'Chana Puri',
    priceRs: 160,
    calories: 340,
    imageUrl: 'https://picsum.photos/seed/bf_chana/400/300',
    veg: true,
    type: MealType.breakfast,
  ),
  MenuItem(
    id: 'bf_alo_bun',
    name: 'Aloo Bun',
    priceRs: 100,
    calories: 200,
    imageUrl: 'https://picsum.photos/seed/bf_bun/400/300',
    veg: true,
    type: MealType.breakfast,
  ),
  MenuItem(
    id: 'bf_suji_halwa_puri',
    name: 'Suji Halwa + Puri',
    priceRs: 170,
    calories: 380,
    imageUrl: 'https://picsum.photos/seed/bf_halwa_puri/400/300',
    veg: true,
    type: MealType.breakfast,
  ),
  MenuItem(
    id: 'bf_chicken_sandwich',
    name: 'Chicken Sandwich',
    priceRs: 150,
    calories: 260,
    imageUrl: 'https://picsum.photos/seed/bf_sandwich/400/300',
    veg: false,
    type: MealType.breakfast,
  ),
];

/// Dinner catalog
const dinnerMenu = [
  MenuItem(
    id: 'dn_paneer_tikka',
    name: 'Paneer Tikka',
    priceRs: 250,
    calories: 280,
    imageUrl: 'https://picsum.photos/seed/dn_paneer_tikka/800/500',
    veg: true,
    type: MealType.dinner,
  ),
  MenuItem(
    id: 'dn_chicken_pulao',
    name: 'Chicken Pulao',
    priceRs: 220,
    calories: 350,
    imageUrl: 'https://picsum.photos/seed/dn_pulao/800/500',
    veg: false,
    type: MealType.dinner,
  ),
  MenuItem(
    id: 'dn_anda_kofta',
    name: 'Anda Kofta',
    priceRs: 200,
    calories: 310,
    imageUrl: 'https://picsum.photos/seed/dn_kofta/800/500',
    veg: false,
    type: MealType.dinner,
  ),
  MenuItem(
    id: 'dn_daal_chawal',
    name: 'Daal Chawal',
    priceRs: 180,
    calories: 290,
    imageUrl: 'https://picsum.photos/seed/dn_daal/800/500',
    veg: true,
    type: MealType.dinner,
  ),
  MenuItem(
    id: 'dn_aloo_keema',
    name: 'Aloo Keema',
    priceRs: 210,
    calories: 330,
    imageUrl: 'https://picsum.photos/seed/dn_keema/800/500',
    veg: false,
    type: MealType.dinner,
  ),
  MenuItem(
    id: 'dn_chana_masala',
    name: 'Chana Masala',
    priceRs: 190,
    calories: 300,
    imageUrl: 'https://picsum.photos/seed/dn_chana/800/500',
    veg: true,
    type: MealType.dinner,
  ),
];

const menu = <MenuItem>[...breakfastMenu, ...dinnerMenu];

final Map<String, MenuItem> _byId = {for (final i in menu) i.id: i};

MenuItem? menuItem(String? id) => id == null ? null : _byId[id];

class PlanPackage {
  const PlanPackage({
    required this.id,
    required this.title,
    required this.tagline,
    required this.priceRs,
    required this.rating,
    required this.imageUrl,
    required this.days,
  });

  final String id;
  final String title;
  final String tagline;
  final int priceRs;
  final double rating;
  final String imageUrl;
  final Map<String, DayPlan> days;
}

const planPackages = <PlanPackage>[
  PlanPackage(
    id: 'premium',
    title: 'Premium Weekly Plan',
    tagline: 'Chef specials, highest quality meals, high protein',
    priceRs: 3500,
    rating: 4.8,
    imageUrl: 'https://picsum.photos/seed/premium-week/200/200',
    days: {
      'Mon': DayPlan(
          breakfastId: 'bf_paneer_paratha', dinnerId: 'dn_chicken_pulao'),
      'Tue':
          DayPlan(breakfastId: 'bf_anda_omelette', dinnerId: 'dn_paneer_tikka'),
      'Wed': DayPlan(breakfastId: 'bf_chana_puri', dinnerId: 'dn_anda_kofta'),
      'Thu': DayPlan(
          breakfastId: 'bf_suji_halwa_puri', dinnerId: 'dn_chicken_pulao'),
      'Fri': DayPlan(
          breakfastId: 'bf_chicken_sandwich', dinnerId: 'dn_paneer_tikka'),
      'Sat':
          DayPlan(breakfastId: 'bf_paneer_paratha', dinnerId: 'dn_anda_kofta'),
      'Sun':
          DayPlan(breakfastId: 'bf_chana_puri', dinnerId: 'dn_chicken_pulao'),
    },
  ),
  PlanPackage(
    id: 'value',
    title: 'Value Weekly Plan',
    tagline: 'Best balance of taste, portions and student budget',
    priceRs: 2800,
    rating: 4.6,
    imageUrl: 'https://picsum.photos/seed/value-week/200/200',
    days: {
      'Mon':
          DayPlan(breakfastId: 'bf_anda_omelette', dinnerId: 'dn_daal_chawal'),
      'Tue': DayPlan(breakfastId: 'bf_alo_bun', dinnerId: 'dn_aloo_keema'),
      'Wed': DayPlan(
          breakfastId: 'bf_paneer_paratha', dinnerId: 'dn_chana_masala'),
      'Thu':
          DayPlan(breakfastId: 'bf_anda_omelette', dinnerId: 'dn_daal_chawal'),
      'Fri': DayPlan(breakfastId: 'bf_chana_puri', dinnerId: 'dn_aloo_keema'),
      'Sat': DayPlan(breakfastId: 'bf_alo_bun', dinnerId: 'dn_daal_chawal'),
      'Sun':
          DayPlan(breakfastId: 'bf_anda_omelette', dinnerId: 'dn_chana_masala'),
    },
  ),
  PlanPackage(
    id: 'saving',
    title: 'Saving Weekly Plan',
    tagline: 'Budget-friendly daily comfort food for hostel life',
    priceRs: 2200,
    rating: 4.5,
    imageUrl: 'https://picsum.photos/seed/saving-week/200/200',
    days: {
      'Mon': DayPlan(breakfastId: 'bf_alo_bun', dinnerId: 'dn_daal_chawal'),
      'Tue':
          DayPlan(breakfastId: 'bf_anda_omelette', dinnerId: 'dn_chana_masala'),
      'Wed': DayPlan(breakfastId: 'bf_alo_bun', dinnerId: 'dn_daal_chawal'),
      'Thu':
          DayPlan(breakfastId: 'bf_anda_omelette', dinnerId: 'dn_daal_chawal'),
      'Fri': DayPlan(breakfastId: 'bf_alo_bun', dinnerId: 'dn_chana_masala'),
      'Sat':
          DayPlan(breakfastId: 'bf_anda_omelette', dinnerId: 'dn_daal_chawal'),
      'Sun': DayPlan(breakfastId: 'bf_alo_bun', dinnerId: 'dn_chana_masala'),
    },
  ),
];
