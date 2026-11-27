import 'package:mamyukk/core/theme/app_colors.dart';
import 'package:mamyukk/core/ui.dart';

/// Gambar ilustrasi clay (aset lokal) dengan fallback ikon bila aset hilang.
class ClayIllustration extends StatelessWidget {
  const ClayIllustration({
    required this.asset,
    this.height,
    this.width,
    this.fit = BoxFit.contain,
    this.fallbackIcon = Icons.ramen_dining_rounded,
    super.key,
  });

  final String asset;
  final double? height;
  final double? width;
  final BoxFit fit;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      height: height,
      width: width,
      fit: fit,
      filterQuality: FilterQuality.medium,
      errorBuilder: (BuildContext context, Object error, StackTrace? stack) {
        return SizedBox(
          height: height,
          width: width,
          child: Center(
            child: Icon(
              fallbackIcon,
              size: (height ?? 96) * 0.6,
              color: AppColors.peach,
            ),
          ),
        );
      },
    );
  }
}
