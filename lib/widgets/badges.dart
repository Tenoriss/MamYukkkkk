import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/core/theme/app_colors.dart';
import 'package:mamyukk/core/theme/app_text_styles.dart';
import 'package:mamyukk/core/theme/clay.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/core/utils/formatters.dart';

/// Harga warung (menonjol, mudah dipindai).
class PriceTag extends StatelessWidget {
  const PriceTag({
    required this.min,
    this.max = 0,
    this.compact = false,
    this.color = AppColors.primaryDark,
    super.key,
  });

  final int min;
  final int max;
  final bool compact;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      Formatters.priceRange(min, max),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: (compact ? AppTextStyles.priceSmall : AppTextStyles.price)
          .copyWith(color: color),
    );
  }
}

/// Pill jarak (meter/kilometer).
class DistanceChip extends StatelessWidget {
  const DistanceChip({
    required this.label,
    this.icon = Icons.near_me_rounded,
    this.background = AppColors.peachSoft,
    this.foreground = AppColors.brown,
    super.key,
  });

  final String label;
  final IconData icon;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: Clay.decoration(
        color: background,
        radius: AppRadius.pill,
        depth: ClayDepth.soft,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 12, color: foreground),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTextStyles.distance.copyWith(color: foreground),
          ),
        ],
      ),
    );
  }
}

/// Status buka/tutup dengan titik indikator.
class OpenStatusBadge extends StatelessWidget {
  const OpenStatusBadge({required this.isOpen, this.label, super.key});

  final bool isOpen;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final Color dot = isOpen ? AppColors.mintDeep : AppColors.danger;
    final Color background = isOpen
        ? AppColors.mintSoft
        : const Color(0xFFFFEFEA);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: Clay.decoration(
        color: background,
        radius: AppRadius.pill,
        depth: ClayDepth.soft,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            label ?? (isOpen ? 'Buka' : 'Tutup'),
            style: AppTextStyles.captionStrong.copyWith(
              fontSize: 11,
              color: isOpen ? const Color(0xFF3F7A52) : AppColors.danger,
            ),
          ),
        ],
      ),
    );
  }
}

/// Rating bintang + jumlah ulasan.
class RatingLabel extends StatelessWidget {
  const RatingLabel({
    required this.rating,
    this.reviewCount,
    this.compact = false,
    super.key,
  });

  final double rating;
  final int? reviewCount;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        const Icon(Icons.star_rounded, size: 15, color: Color(0xFFF2B33D)),
        const SizedBox(width: 3),
        Text(
          Formatters.rating(rating),
          style: AppTextStyles.captionStrong.copyWith(
            fontSize: compact ? 11.5 : 12.5,
          ),
        ),
        if (reviewCount != null) ...<Widget>[
          const SizedBox(width: 3),
          Text(
            '($reviewCount)',
            style: AppTextStyles.caption.copyWith(
              fontSize: compact ? 10.5 : 11.5,
            ),
          ),
        ],
      ],
    );
  }
}

/// Label kecil untuk menandai data contoh / draft lokal.
class NoteBadge extends StatelessWidget {
  const NoteBadge({
    required this.label,
    this.icon = Icons.info_outline_rounded,
    this.background = AppColors.butterSoft,
    this.foreground = AppColors.brownSoft,
    super.key,
  });

  final String label;
  final IconData icon;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: Clay.decoration(
        color: background,
        radius: AppRadius.pill,
        depth: ClayDepth.soft,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 12, color: foreground),
          const SizedBox(width: 5),
          Text(label, style: AppTextStyles.micro.copyWith(color: foreground)),
        ],
      ),
    );
  }
}
