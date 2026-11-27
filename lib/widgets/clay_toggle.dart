import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/core/theme/app_colors.dart';
import 'package:mamyukk/core/theme/clay.dart';
import 'package:mamyukk/core/ui.dart';

/// Switch kustom bergaya clay (menghindari perbedaan API Switch antar versi).
class ClayToggle extends StatelessWidget {
  const ClayToggle({
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    super.key,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: value,
      label: semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(!value),
        child: AnimatedContainer(
          duration: AppDurations.fast,
          width: 52,
          height: 30,
          padding: const EdgeInsets.all(3),
          decoration: Clay.inset(
            color: value ? AppColors.primary : const Color(0xFFE7DACD),
            radius: AppRadius.pill,
          ),
          child: AnimatedAlign(
            duration: AppDurations.fast,
            curve: Curves.easeOut,
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 24,
              height: 24,
              decoration: Clay.decoration(
                color: AppColors.white,
                radius: 12,
                depth: ClayDepth.soft,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
