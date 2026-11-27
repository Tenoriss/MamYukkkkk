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
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: gradientColors ?? AppColors.warmGradient,
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          if (showDecorations) ...<Widget>[
            const Positioned(
              top: -80,
              right: -60,
              child: _Blob(size: 220, color: Color(0x59FFD8C2)),
            ),
            const Positioned(
              bottom: 140,
              left: -70,
              child: _Blob(size: 180, color: Color(0x40A9D9B3)),
            ),
            const Positioned(
              top: 210,
              left: -90,
              child: _Blob(size: 150, color: Color(0x33FFE08A)),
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
