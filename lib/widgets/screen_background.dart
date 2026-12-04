import 'package:mamyukk/core/theme/app_colors.dart';
import 'package:mamyukk/core/ui.dart';

/// Latar cream dengan blob dekoratif lembut (tanpa blur agar tetap ringan).
class ScreenBackground extends StatelessWidget {
  const ScreenBackground({
    required this.child,
    this.showDecorations = true,
    this.gradientColors,
    super.key,
  });

  final Widget child;
  final bool showDecorations;
  final List<Color>? gradientColors;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final List<Color> effectiveGradient = isDark
        ? AppColors.nightGradient
        : (gradientColors ?? AppColors.warmGradient);

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: effectiveGradient,
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          if (showDecorations) ...<Widget>[
            Positioned(
              top: -80,
              right: -60,
              child: _Blob(
                size: 220,
                color: isDark
                    ? const Color(0x24FF784F)
                    : const Color(0x59FFD8C2),
              ),
            ),
            Positioned(
              bottom: 140,
              left: -70,
              child: _Blob(
                size: 180,
                color: isDark
                    ? const Color(0x1FA9D9B3)
                    : const Color(0x40A9D9B3),
              ),
            ),
            Positioned(
              top: 210,
              left: -90,
              child: _Blob(
                size: 150,
                color: isDark
                    ? const Color(0x1FFFE08A)
                    : const Color(0x33FFE08A),
              ),
            ),
          ],
          child,
        ],
      ),
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}
