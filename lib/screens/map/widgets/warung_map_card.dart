import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/core/theme/app_text_styles.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/models/warung.dart';
import 'package:mamyukk/widgets/badges.dart';
import 'package:mamyukk/widgets/clay_button.dart';
import 'package:mamyukk/widgets/clay_card.dart';
import 'package:mamyukk/widgets/clay_icon_button.dart';
import 'package:mamyukk/widgets/warung_image.dart';

/// Kartu bawah yang muncul saat marker warung dipilih di peta.
class WarungMapCard extends StatelessWidget {
  const WarungMapCard({
    required this.warung,
    required this.onOpenDetail,
    required this.onDismiss,
    super.key,
  });

  final Warung warung;
  final VoidCallback onOpenDetail;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return ClayCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      radius: AppRadius.lg,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.sm),
                child: WarungImage(warung: warung, width: 64, height: 64),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      warung.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.h3,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      warung.address,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption,
                    ),
                    const SizedBox(height: 6),
                    // Wrap (bukan Row) supaya harga + jarak tidak overflow
                    // saat kartu sempit / text scale besar.
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        PriceTag(
                          min: warung.priceMin,
                          max: warung.priceMax,
                          compact: true,
                        ),
                        if (warung.hasDistance)
                          DistanceChip(label: warung.distanceLabel),
                      ],
                    ),
                  ],
                ),
              ),
              ClayIconButton(
                icon: Icons.close_rounded,
                size: 30,
                onTap: onDismiss,
                tooltip: 'Tutup',
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ClayButton(
            label: 'Lihat detail warung',
            icon: Icons.arrow_forward_rounded,
            size: ClayButtonSize.medium,
            onPressed: onOpenDetail,
          ),
        ],
      ),
    );
  }
}
