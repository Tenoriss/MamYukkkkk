import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/core/theme/app_colors.dart';
import 'package:mamyukk/core/theme/app_text_styles.dart';
import 'package:mamyukk/core/theme/clay.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/widgets/clay_button.dart';
import 'package:mamyukk/widgets/clay_card.dart';
import 'package:mamyukk/widgets/illustration.dart';

/// Banner ajakan membuka Mode Begadang (21:00 – 04:00 pagi, otomatis mode gelap).
class BegadangBanner extends StatelessWidget {
  const BegadangBanner({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ClayCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
      ),
      radius: AppRadius.lg,
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: AppColors.begadangBannerGradient,
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: Clay.decoration(
                    color: AppColors.nightElevated,
                    radius: AppRadius.pill,
                    depth: ClayDepth.soft,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Icon(
                        Icons.nightlight_round,
                        size: 13,
                        color: AppColors.butter,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'MODE BEGADANG · 21.00–04.00',
                        style: AppTextStyles.micro.copyWith(
                          color: AppColors.butter,
                          fontSize: 9.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Lapar waktu\nnugas malam?',
                  style: AppTextStyles.h2.copyWith(
                    color: AppColors.nightText,
                    fontSize: 19,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Warung buka 21.00–04.00 · otomatis mode gelap',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.nightSubtext,
                    fontSize: 11.5,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                ClayButton(
                  label: 'Masuk Mode Begadang',
                  icon: Icons.dark_mode_rounded,
                  size: ClayButtonSize.small,
                  variant: ClayButtonVariant.primary,
                  expand: false,
                  onPressed: onTap,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: SizedBox(
              width: 96,
              height: 96,
              child: FittedBox(
                fit: BoxFit.contain,
                child: ClayIllustration(
                  asset: AppAssets.mascot,
                  height: 96,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
