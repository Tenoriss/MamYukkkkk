import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/core/theme/app_colors.dart';
import 'package:mamyukk/core/theme/app_text_styles.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/models/warung.dart';
import 'package:mamyukk/widgets/badges.dart';
import 'package:mamyukk/widgets/clay_card.dart';
import 'package:mamyukk/widgets/favorite_heart.dart';
import 'package:mamyukk/widgets/warung_image.dart';

/// Layout kartu warung.
enum FoodCardLayout {
  /// Gambar di kiri — dipakai di daftar Explore, Favorit, Budget.
  horizontal,

  /// Gambar di atas — dipakai di rail rekomendasi Home.
  vertical,
}

/// Kartu warung dengan harga & jarak yang mudah dipindai.
class FoodCard extends StatelessWidget {
  const FoodCard({
    required this.warung,
    required this.onTap,
    this.layout = FoodCardLayout.horizontal,
    this.showFavorite = true,
    this.width,
    super.key,
  });

  final Warung warung;
  final VoidCallback onTap;
  final FoodCardLayout layout;
  final bool showFavorite;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return layout == FoodCardLayout.horizontal
        ? _HorizontalFoodCard(
            warung: warung,
            onTap: onTap,
            showFavorite: showFavorite,
          )
        : _VerticalFoodCard(
            warung: warung,
            onTap: onTap,
            showFavorite: showFavorite,
            width: width,
          );
  }
}

class _HorizontalFoodCard extends StatelessWidget {
  const _HorizontalFoodCard({
    required this.warung,
    required this.onTap,
    required this.showFavorite,
  });

  final Warung warung;
  final VoidCallback onTap;
  final bool showFavorite;

  @override
  Widget build(BuildContext context) {
    return ClayCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md - 2),
      radius: AppRadius.lg - 4,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.sm + 2),
            child: WarungImage(warung: warung, width: 92, height: 92),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        warung.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.h3,
                      ),
                    ),
                    if (showFavorite)
                      FavoriteHeart(warungId: warung.id, size: 32),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        warung.categoryLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    RatingLabel(
                      rating: warung.rating,
                      reviewCount: warung.reviewCount,
                      compact: true,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: PriceTag(
                        min: warung.priceMin,
                        max: warung.priceMax,
                        compact: true,
                      ),
                    ),
                    if (warung.hasDistance)
                      DistanceChip(label: warung.distanceLabel),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VerticalFoodCard extends StatelessWidget {
  const _VerticalFoodCard({
    required this.warung,
    required this.onTap,
    required this.showFavorite,
    this.width,
  });

  final Warung warung;
  final VoidCallback onTap;
  final bool showFavorite;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width ?? 196,
      child: ClayCard(
        onTap: onTap,
        padding: const EdgeInsets.all(AppSpacing.sm),
        radius: AppRadius.lg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Stack(
              children: <Widget>[
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: WarungImage(
                    warung: warung,
                    height: 100,
                    width: double.infinity,
                  ),
                ),
                if (warung.hasDistance)
                  Positioned(
                    left: 6,
                    bottom: 6,
                    child: DistanceChip(label: warung.distanceLabel),
                  ),
                if (showFavorite)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: FavoriteHeart(warungId: warung.id, size: 30),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                4,
                AppSpacing.sm,
                4,
                AppSpacing.xs,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    warung.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.subtitle,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: <Widget>[
                      Flexible(
                        child: Text(
                          warung.categoryLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.micro.copyWith(
                            color: AppColors.muted,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      RatingLabel(rating: warung.rating, compact: true),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: PriceTag(
                          min: warung.priceMin,
                          max: warung.priceMax,
                          compact: true,
                        ),
                      ),
                      OpenStatusBadge(isOpen: warung.isOpenNow),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
