import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/core/theme/app_colors.dart';
import 'package:mamyukk/core/theme/app_text_styles.dart';
import 'package:mamyukk/core/theme/clay.dart';
import 'package:mamyukk/core/ui.dart';

/// Varian warna tombol clay.
enum ClayButtonVariant { primary, secondary, mint, butter, ghost, danger }

/// Ukuran tombol clay.
enum ClayButtonSize { small, medium, large }

/// Tombol claymorphism dengan animasi tekan (tertekan = inset).
class ClayButton extends StatefulWidget {
  const ClayButton({
    required this.label,
    this.onPressed,
    this.icon,
    this.variant = ClayButtonVariant.primary,
    this.size = ClayButtonSize.large,
    this.expand = true,
    this.isLoading = false,
    this.semanticLabel,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final ClayButtonVariant variant;
  final ClayButtonSize size;

  /// True = selebar parent.
  final bool expand;
  final bool isLoading;
  final String? semanticLabel;

  bool get _enabled => onPressed != null && !isLoading;

  @override
  State<ClayButton> createState() => _ClayButtonState();
}

class _ClayButtonState extends State<ClayButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (!widget._enabled || _pressed == value) return;
    setState(() => _pressed = value);
  }

  _ButtonColors get _colors {
    switch (widget.variant) {
      case ClayButtonVariant.primary:
        return const _ButtonColors(AppColors.primary, AppColors.white);
      case ClayButtonVariant.secondary:
        return const _ButtonColors(AppColors.white, AppColors.brown);
      case ClayButtonVariant.mint:
        return const _ButtonColors(AppColors.mint, AppColors.brown);
      case ClayButtonVariant.butter:
        return const _ButtonColors(AppColors.butter, AppColors.brown);
      case ClayButtonVariant.ghost:
        return const _ButtonColors(AppColors.transparent, AppColors.brownSoft);
      case ClayButtonVariant.danger:
        return const _ButtonColors(AppColors.danger, AppColors.white);
    }
  }

  double get _height {
    switch (widget.size) {
      case ClayButtonSize.small:
        return 40;
      case ClayButtonSize.medium:
        return 48;
      case ClayButtonSize.large:
        return 56;
    }
  }

  double get _radius =>
      widget.size == ClayButtonSize.small ? AppRadius.sm + 2 : AppRadius.md + 2;

  @override
  Widget build(BuildContext context) {
    final _ButtonColors colors = _colors;
    final bool enabled = widget._enabled;
    final TextStyle textStyle = widget.size == ClayButtonSize.small
        ? AppTextStyles.buttonSmall
        : AppTextStyles.button;
    final ClayDepth depth = widget.variant == ClayButtonVariant.ghost
        ? ClayDepth.flat
        : (_pressed ? ClayDepth.pressed : ClayDepth.raised);

    Widget content;
    if (widget.isLoading) {
      content = SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2.2,
          valueColor: AlwaysStoppedAnimation<Color>(colors.foreground),
        ),
      );
    } else {
      content = Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          if (widget.icon != null) ...<Widget>[
            Icon(widget.icon, size: 18, color: colors.foreground),
            const SizedBox(width: AppSpacing.sm),
          ],
          Flexible(
            child: Text(
              widget.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textStyle.copyWith(color: colors.foreground),
            ),
          ),
        ],
      );
    }

    final Widget button = AnimatedScale(
      scale: _pressed ? 0.98 : 1,
      duration: AppDurations.fast,
      curve: Curves.easeOut,
      child: AnimatedContainer(
        duration: AppDurations.fast,
        height: _height,
        padding: EdgeInsets.symmetric(
          horizontal: widget.size == ClayButtonSize.small ? 14 : 22,
        ),
        decoration: Clay.decoration(
          color: colors.background,
          radius: _radius,
          depth: depth,
          inset: _pressed,
        ),
        child: Center(widthFactor: 1, child: content),
      ),
    );

    final Widget sized = widget.expand
        ? SizedBox(width: double.infinity, child: button)
        : button;

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel ?? widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: enabled ? widget.onPressed : null,
        child: enabled ? sized : Opacity(opacity: 0.55, child: sized),
      ),
    );
  }
}

class _ButtonColors {
  const _ButtonColors(this.background, this.foreground);

  final Color background;
  final Color foreground;
}
