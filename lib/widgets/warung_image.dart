import 'package:mamyukk/core/theme/app_colors.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/models/warung.dart';

/// Gambar warung: aset lokal (Fase 1) atau URL jaringan (Fase 2).
///
/// `cacheWidth` dipakai agar gambar didekode sesuai ukuran tampil — penting
/// untuk perangkat RAM kecil.
class WarungImage extends StatelessWidget {
  const WarungImage({
    required this.warung,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.cacheWidth = 360,
    super.key,
  });

  final Warung warung;
  final double? width;
  final double? height;
  final BoxFit fit;
  final int cacheWidth;

  Widget _fallback() => Container(
    width: width,
    height: height,
    color: AppColors.peachSoft,
    child: const Center(
      child: Icon(Icons.restaurant_rounded, color: AppColors.peach, size: 28),
    ),
  );

  @override
  Widget build(BuildContext context) {
    if (warung.imageAsset.isEmpty) return _fallback();

    if (warung.hasLocalAsset) {
      return Image.asset(
        warung.imageAsset,
        width: width,
        height: height,
        fit: fit,
        cacheWidth: cacheWidth,
        filterQuality: FilterQuality.low,
        errorBuilder: (_, _, _) => _fallback(),
      );
    }

    return Image.network(
      warung.imageAsset,
      width: width,
      height: height,
      fit: fit,
      cacheWidth: cacheWidth,
      filterQuality: FilterQuality.low,
      errorBuilder: (_, _, _) => _fallback(),
      loadingBuilder:
          (BuildContext context, Widget child, ImageChunkEvent? progress) {
            if (progress == null) return child;
            return Container(
              width: width,
              height: height,
              color: AppColors.peachSoft,
              child: const Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            );
          },
    );
  }
}
