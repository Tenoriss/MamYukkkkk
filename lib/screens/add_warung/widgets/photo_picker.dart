import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/core/theme/app_colors.dart';
import 'package:mamyukk/core/theme/app_text_styles.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/widgets/pressable.dart';

/// Pemilih foto contoh (Fase 1 tanpa image_picker / upload server).
class PhotoPicker extends StatelessWidget {
  const PhotoPicker({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          height: 88,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: AppAssets.samplePhotos.length,
            clipBehavior: Clip.none,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (BuildContext context, int index) {
              final String asset = AppAssets.samplePhotos[index];
              final bool isSelected = asset == selected;
              return Semantics(
                button: true,
                selected: isSelected,
                label: 'Foto contoh ${index + 1}',
                child: PressableScale(
                  onTap: () => onSelected(asset),
                  child: AnimatedContainer(
                    duration: AppDurations.fast,
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.hairline,
                        width: isSelected ? 2.5 : 1,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      fit: StackFit.expand,
                      children: <Widget>[
                        Image.asset(
                          asset,
                          fit: BoxFit.cover,
                          cacheWidth: 220,
                          filterQuality: FilterQuality.low,
                          errorBuilder: (_, _, _) =>
                              Container(color: AppColors.peachSoft),
                        ),
                        if (isSelected)
                          Container(
                            color: AppColors.innerShadow,
                            alignment: Alignment.center,
                            child: Container(
                              padding: const EdgeInsets.all(3),
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.check_rounded,
                                size: 14,
                                color: AppColors.white,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Pilih dari foto contoh bawaan aplikasi.',
          style: AppTextStyles.caption,
        ),
      ],
    );
  }
}
