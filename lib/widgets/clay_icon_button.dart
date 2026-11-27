import 'package:mamyukk/core/theme/app_colors.dart';
import 'package:mamyukk/core/theme/clay.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/widgets/pressable.dart';

/// Tombol ikon bulat bergaya clay (back, favorit, filter, dsb).
class ClayIconButton extends StatelessWidget {
  const ClayIconButton({
    required this.icon,
    required this.onTap,
    this.size = 44,
    this.background = AppColors.white,
    this.iconColor = AppColors.brown,
    this.depth = ClayDepth.soft,
    this.tooltip,
    super.key,
  });

  final IconData icon;
  final VoidCallback onTap;
  final double size;
  final Color background;
  final Color iconColor;
  final ClayDepth depth;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: tooltip,
      child: Tooltip(
        message: tooltip ?? '',
        child: PressableScale(
          onTap: onTap,
          scale: 0.92,
          child: Container(
            width: size,
            height: size,
            decoration: Clay.decoration(
              color: background,
              radius: size / 2,
              depth: depth,
            ),
            child: Center(
              child: Icon(icon, size: size * 0.46, color: iconColor),
            ),
          ),
        ),
      ),
    );
  }
}
