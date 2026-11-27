import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/core/theme/app_colors.dart';
import 'package:mamyukk/core/theme/clay.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/widgets/pressable.dart';

/// Kartu clay dasar: radius konsisten + bayangan lembut + highlight.
class ClayCard extends StatelessWidget {
  const ClayCard({
    this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.color = AppColors.white,
    this.radius = AppRadius.lg,
    this.depth = ClayDepth.soft,
    this.gradient,
    this.border,
    this.onTap,
    this.onLongPress,
    this.inset = false,
    this.clipBehavior = Clip.none,
    this.width,
    this.height,
    super.key,
  });

  final Widget? child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final double radius;
  final ClayDepth depth;
  final Gradient? gradient;
  final BoxBorder? border;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool inset;
  final Clip clipBehavior;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final Widget card = Container(
      width: width,
      height: height,
      padding: padding,
      clipBehavior: clipBehavior,
      decoration: Clay.decoration(
        color: color,
        radius: radius,
        depth: depth,
        gradient: gradient,
        border: border,
        inset: inset,
      ),
      child: child,
    );

    if (onTap == null && onLongPress == null) return card;
    return PressableScale(onTap: onTap, onLongPress: onLongPress, child: card);
  }
}
