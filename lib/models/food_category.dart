import 'package:mamyukk/core/theme/app_colors.dart';
import 'package:mamyukk/core/ui.dart';

/// Kategori kuliner Mamyukk.
///
/// Disimpan sebagai enum agar filter kategori type-safe, sekaligus mudah
/// dipetakan ke tabel `categories` di backend pada Fase 2 (`id` = slug).
enum FoodCategory {
  all(
    id: 'all',
    label: 'Semua',
    icon: Icons.grid_view_rounded,
    tint: AppColors.primary,
  ),
  bakso(
    id: 'bakso',
    label: 'Bakso',
    icon: Icons.soup_kitchen_rounded,
    tint: AppColors.primary,
  ),
  mieAyam(
    id: 'mie_ayam',
    label: 'Mie Ayam',
    icon: Icons.ramen_dining_rounded,
    tint: AppColors.butter,
  ),
  nasiGoreng(
    id: 'nasi_goreng',
    label: 'Nasi Goreng',
    icon: Icons.rice_bowl_rounded,
    tint: AppColors.peach,
  ),
  ayamGeprek(
    id: 'ayam_geprek',
    label: 'Ayam Geprek',
    icon: Icons.local_fire_department_rounded,
    tint: AppColors.primary,
  ),
  sate(
    id: 'sate',
    label: 'Sate',
    icon: Icons.kebab_dining_rounded,
    tint: AppColors.brownSoft,
  ),
  soto(
    id: 'soto',
    label: 'Soto',
    icon: Icons.emoji_food_beverage_rounded,
    tint: AppColors.mint,
  ),
  rumahan(
    id: 'rumahan',
    label: 'Masakan Rumahan',
    icon: Icons.dinner_dining_rounded,
    tint: AppColors.mint,
  ),
  jajanan(
    id: 'jajanan',
    label: 'Jajanan',
    icon: Icons.bakery_dining_rounded,
    tint: AppColors.butter,
  ),
  minuman(
    id: 'minuman',
    label: 'Minuman',
    icon: Icons.local_cafe_rounded,
    tint: AppColors.mint,
  );

  const FoodCategory({
    required this.id,
    required this.label,
    required this.icon,
    required this.tint,
  });

  /// Slug kategori (cocok dengan kolom `category` di API).
  final String id;
  final String label;
  final IconData icon;
  final Color tint;

  /// Semua kategori untuk chip filter.
  static List<FoodCategory> get filters => values
      .where((FoodCategory c) => c != FoodCategory.all)
      .toList(growable: false);

  static FoodCategory fromId(String id) {
    for (final FoodCategory category in values) {
      if (category.id == id) return category;
    }
    return FoodCategory.all;
  }
}
