import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/core/theme/app_colors.dart';
import 'package:mamyukk/core/theme/app_text_styles.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/widgets/clay_button.dart';
import 'package:mamyukk/widgets/clay_card.dart';
import 'package:mamyukk/widgets/illustration.dart';

/// Banner ajakan membuka Mode Tanggal Tua.
///
/// Tinggi mengikuti konten (bukan angka tetap) supaya aman terhadap
/// pembesaran teks dan layar kecil.
class TanggalTuaBanner extends StatelessWidget {
  const TanggalTuaBanner({required this.onTap, super.key});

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
        colors: AppColors.bannerGradient,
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
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Icon(
                        Icons.savings_rounded,
                        size: 13,
                        color: AppColors.primaryDark,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'MODE TANGGAL TUA',
                        style: AppTextStyles.micro.copyWith(
                          color: AppColors.primaryDark,
                          fontSize: 9.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Makan enak\ntanpa boros',
                  style: AppTextStyles.h2.copyWith(fontSize: 19, height: 1.15),
                ),
                const SizedBox(height: 4),
                Text(
                  'Pilihan di bawah Rp 10 rb',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.brownSoft,
                    fontSize: 11.5,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                ClayButton(
                  label: 'Cek sekarang',
                  icon: Icons.arrow_forward_rounded,
                  size: ClayButtonSize.small,
                  variant: ClayButtonVariant.secondary,
                  expand: false,
                  onPressed: onTap,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          // Ilustrasi dibatasi ukurannya agar aman di layar sempit.
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: SizedBox(
              width: 96,
              height: 96,
              child: FittedBox(
                fit: BoxFit.cover,
                child: ClayIllustration(
                  asset: 'assets/images/onboarding_budget.png',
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
