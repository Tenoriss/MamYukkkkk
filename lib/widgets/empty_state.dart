import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/core/theme/app_colors.dart';
import 'package:mamyukk/core/theme/app_text_styles.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/widgets/clay_button.dart';
import 'package:mamyukk/widgets/illustration.dart';

/// Empty state dengan maskot clay.
class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.title,
    required this.message,
    this.asset = AppAssets.mascot,
    this.actionLabel,
    this.onAction,
    this.actionIcon,
    super.key,
  });

  final String title;
  final String message;
  final String asset;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData? actionIcon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ClayIllustration(asset: asset, height: 148),
            const SizedBox(height: AppSpacing.lg),
            Text(title, textAlign: TextAlign.center, style: AppTextStyles.h3),
            const SizedBox(height: AppSpacing.sm),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.body.copyWith(color: AppColors.muted),
            ),
            if (actionLabel != null && onAction != null) ...<Widget>[
              const SizedBox(height: AppSpacing.xl),
              ClayButton(
                label: actionLabel!,
                icon: actionIcon,
                onPressed: onAction,
                expand: false,
                size: ClayButtonSize.medium,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
