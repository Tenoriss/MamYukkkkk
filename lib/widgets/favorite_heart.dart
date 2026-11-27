import 'package:mamyukk/core/theme/app_colors.dart';
import 'package:mamyukk/core/theme/clay.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/providers/favorites_provider.dart';
import 'package:mamyukk/widgets/pressable.dart';
import 'package:provider/provider.dart';

/// Tombol hati favorit yang terhubung ke [FavoritesProvider].
class FavoriteHeart extends StatelessWidget {
  const FavoriteHeart({
    required this.warungId,
    this.size = 36,
    this.background = AppColors.white,
    this.onChanged,
    super.key,
  });

  final String warungId;
  final double size;
  final Color background;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final FavoritesProvider favorites = context.watch<FavoritesProvider>();
    final bool isFavorite = favorites.isFavorite(warungId);

    return Semantics(
      button: true,
      label: isFavorite ? 'Hapus dari favorit' : 'Simpan ke favorit',
      child: PressableScale(
        scale: 0.88,
        onTap: () async {
          final bool nowFavorite = await favorites.toggle(warungId);
          onChanged?.call(nowFavorite);
        },
        child: Container(
          width: size,
          height: size,
          decoration: Clay.decoration(
            color: isFavorite ? AppColors.peach : background,
            radius: size / 2,
            depth: ClayDepth.soft,
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            transitionBuilder: (Widget child, Animation<double> animation) =>
                ScaleTransition(scale: animation, child: child),
            child: Icon(
              isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              key: ValueKey<bool>(isFavorite),
              size: size * 0.5,
              color: isFavorite ? AppColors.primaryDark : AppColors.muted,
            ),
          ),
        ),
      ),
    );
  }
}
