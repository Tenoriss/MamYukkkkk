import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/core/theme/app_colors.dart';
import 'package:mamyukk/core/theme/app_text_styles.dart';
import 'package:mamyukk/core/theme/clay.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/models/food_category.dart';
import 'package:mamyukk/widgets/pressable.dart';

/// Chip kategori kuliner (varian terpilih = clay timbul berwarna).
class CategoryChip extends StatelessWidget {
  const CategoryChip({
    required this.category,
    required this.selected,
    required this.onTap,
    this.compact = false,
    super.key,
  });

  final FoodCategory category;
  final bool selected;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final Color background = selected ? AppColors.primary : AppColors.white;
    final Color foreground = selected ? AppColors.white : AppColors.brown;
    final double height = compact ? 38 : 44;

    return Semantics(
      button: true,
      selected: selected,
      label: 'Kategori ${category.label}',
      child: PressableScale(
        onTap: onTap,
        scale: 0.95,
        child: AnimatedContainer(
          duration: AppDurations.fast,
          height: height,
          padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 14),
          decoration: Clay.decoration(
            color: background,
            radius: AppRadius.pill,
            depth: selected ? ClayDepth.raised : ClayDepth.soft,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                category.icon,
                size: compact ? 15 : 17,
                // Tint dasar terlalu muda di atas putih; dinaikkan kontrasnya
                // agar ikon tetap terbaca (WCAG-friendly untuk ikon 17px).
                color: selected
                    ? AppColors.white
                    : Color.lerp(category.tint, AppColors.brown, 0.42)!,
              ),
              const SizedBox(width: AppSpacing.sm - 2),
              Text(
                category.label,
                style:
                    (compact
                            ? AppTextStyles.captionStrong
                            : AppTextStyles.label)
                        .copyWith(color: foreground),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Chip generik untuk filter (harga, sorting, radius).
class FilterChipClay extends StatelessWidget {
  const FilterChipClay({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: PressableScale(
        onTap: onTap,
        scale: 0.95,
        child: AnimatedContainer(
          duration: AppDurations.fast,
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: Clay.decoration(
            color: selected ? AppColors.brown : AppColors.white,
            radius: AppRadius.pill,
            depth: selected ? ClayDepth.flat : ClayDepth.soft,
            inset: selected,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(
                  icon,
                  size: 15,
                  color: selected ? AppColors.butter : AppColors.muted,
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: AppTextStyles.captionStrong.copyWith(
                  color: selected ? AppColors.background : AppColors.brownSoft,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
