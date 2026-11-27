import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/core/theme/app_colors.dart';
import 'package:mamyukk/core/theme/app_text_styles.dart';
import 'package:mamyukk/core/theme/clay.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/widgets/pressable.dart';

/// Satu item bottom navigation.
class MamyukkNavItem {
  const MamyukkNavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
}

/// Bottom navigation clay yang melayang di atas konten.
class MamyukkBottomNav extends StatelessWidget {
  const MamyukkBottomNav({
    required this.currentIndex,
    required this.onSelect,
    super.key,
  });

  final int currentIndex;
  final ValueChanged<int> onSelect;

  static const List<MamyukkNavItem> items = <MamyukkNavItem>[
    MamyukkNavItem(
      label: 'Home',
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
    ),
    MamyukkNavItem(
      label: 'Jelajah',
      icon: Icons.explore_outlined,
      activeIcon: Icons.explore_rounded,
    ),
    MamyukkNavItem(
      label: 'Peta',
      icon: Icons.map_outlined,
      activeIcon: Icons.map_rounded,
    ),
    MamyukkNavItem(
      label: 'Favorit',
      icon: Icons.favorite_border_rounded,
      activeIcon: Icons.favorite_rounded,
    ),
    MamyukkNavItem(
      label: 'Profil',
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.md,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xs + 2,
            vertical: AppSpacing.xs + 2,
          ),
          decoration: Clay.decoration(
            color: AppColors.white,
            radius: AppRadius.xl,
            depth: ClayDepth.raised,
          ),
          child: Row(
            children: <Widget>[
              for (int index = 0; index < items.length; index++)
                Expanded(
                  child: _NavButton(
                    item: items[index],
                    selected: currentIndex == index,
                    onTap: () => onSelect(index),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final MamyukkNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color foreground = selected ? AppColors.white : AppColors.muted;
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: PressableScale(
        onTap: onTap,
        scale: 0.94,
        child: AnimatedContainer(
          duration: AppDurations.fast,
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          decoration: selected
              ? Clay.decoration(
                  color: AppColors.primary,
                  radius: AppRadius.md,
                  depth: ClayDepth.flat,
                )
              : const BoxDecoration(color: AppColors.transparent),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                selected ? item.activeIcon : item.icon,
                size: 21,
                color: foreground,
              ),
              const SizedBox(height: 3),
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.navLabel.copyWith(color: foreground),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
