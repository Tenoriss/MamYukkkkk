import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/core/theme/app_colors.dart';
import 'package:mamyukk/core/theme/app_text_styles.dart';
import 'package:mamyukk/core/theme/clay.dart';
import 'package:mamyukk/core/ui.dart';

/// Input teks form bergaya clay (efek inset).
class ClayTextField extends StatelessWidget {
  const ClayTextField({
    required this.label,
    this.controller,
    this.hint,
    this.validator,
    this.keyboardType,
    this.maxLines = 1,
    this.minLines,
    this.prefixIcon,
    this.suffix,
    this.textInputAction,
    this.helperText,
    this.enabled = true,
    this.autofocus = false,
    this.textCapitalization = TextCapitalization.sentences,
    super.key,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final int maxLines;
  final int? minLines;
  final IconData? prefixIcon;
  final Widget? suffix;
  final TextInputAction? textInputAction;
  final String? helperText;
  final bool enabled;
  final bool autofocus;
  final TextCapitalization textCapitalization;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label, style: AppTextStyles.label),
        const SizedBox(height: AppSpacing.sm - 2),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md + 2),
          decoration: Clay.inset(radius: AppRadius.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              if (prefixIcon != null) ...<Widget>[
                Icon(prefixIcon, size: 18, color: AppColors.muted),
                const SizedBox(width: AppSpacing.sm),
              ],
              Expanded(
                child: TextFormField(
                  controller: controller,
                  validator: validator,
                  keyboardType: keyboardType,
                  maxLines: maxLines,
                  minLines: minLines,
                  textInputAction: textInputAction,
                  enabled: enabled,
                  autofocus: autofocus,
                  textCapitalization: textCapitalization,
                  style: enabled
                      ? AppTextStyles.bodyMedium
                      : AppTextStyles.body.copyWith(color: AppColors.muted),
                  cursorColor: AppColors.primary,
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 15),
                    hintText: hint,
                    hintStyle: AppTextStyles.body.copyWith(
                      color: AppColors.muted,
                    ),
                    errorStyle: AppTextStyles.caption.copyWith(
                      color: AppColors.danger,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              ?suffix,
            ],
          ),
        ),
        if (helperText != null)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 4),
            child: Text(helperText!, style: AppTextStyles.caption),
          ),
      ],
    );
  }
}
