import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/core/theme/app_colors.dart';
import 'package:mamyukk/core/theme/app_text_styles.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/core/utils/formatters.dart';
import 'package:mamyukk/models/user_profile.dart';
import 'package:mamyukk/providers/auth_provider.dart';
import 'package:mamyukk/providers/location_provider.dart';
import 'package:mamyukk/providers/profile_provider.dart';
import 'package:mamyukk/screens/location/widgets/location_options_sheet.dart';
import 'package:mamyukk/widgets/clay_card.dart';
import 'package:mamyukk/widgets/pressable.dart';
import 'package:mamyukk/widgets/search_field.dart';
import 'package:provider/provider.dart';

/// Header Home: sapaan, avatar, info lokasi, dan search field.
class HomeHeader extends StatelessWidget {
  const HomeHeader({
    required this.searchController,
    required this.onSearchSubmitted,
    required this.onOpenProfile,
    super.key,
  });

  final TextEditingController searchController;
  final ValueChanged<String> onSearchSubmitted;
  final VoidCallback onOpenProfile;

  @override
  Widget build(BuildContext context) {
    final AuthProvider auth = context.watch<AuthProvider>();
    final UserProfile profile = context.watch<ProfileProvider>().profile;
    final LocationProvider location = context.watch<LocationProvider>();
    final String displayName = auth.isSignedIn
        ? auth.displayName
        : profile.name;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenX,
        AppSpacing.sm,
        AppSpacing.screenX,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '${Formatters.greeting(DateTime.now())}, $displayName 👋',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption.copyWith(
                        fontSize: 12.5,
                        color: AppColors.brownSoft,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text('Mau makan apa hari ini?', style: AppTextStyles.h2),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              _AvatarButton(
                initials: Formatters.initials(displayName),
                onTap: onOpenProfile,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md + 2),
          ClayCard(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm + 2,
            ),
            radius: AppRadius.md,
            onTap: () => showLocationOptionsSheet(context),
            child: Row(
              children: <Widget>[
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: AppColors.peachSoft,
                    borderRadius: BorderRadius.circular(AppRadius.xs),
                  ),
                  child: const Icon(
                    Icons.place_rounded,
                    size: 17,
                    color: AppColors.primaryDark,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm + 2),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Flexible(
                            child: Text(
                              location.hasCoordinate
                                  ? AppDefaults.areaLabel
                                  : 'Lokasi belum aktif',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.bodyStrong,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 16,
                            color: AppColors.muted,
                          ),
                        ],
                      ),
                      Text(
                        location.hasCoordinate
                            ? '${location.compactStatusLabel} · ${location.coordinateShortLabel}'
                            : 'Ketuk untuk mengaktifkan lokasi',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption.copyWith(fontSize: 11),
                      ),
                    ],
                  ),
                ),
                if (location.isBusy)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  const Icon(
                    Icons.tune_rounded,
                    size: 16,
                    color: AppColors.muted,
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppSearchField(
            controller: searchController,
            onSubmitted: onSearchSubmitted,
            onChanged: (_) {},
            hintText: 'Cari bakso, mie ayam, atau daerah…',
          ),
        ],
      ),
    );
  }
}

class _AvatarButton extends StatelessWidget {
  const _AvatarButton({required this.initials, required this.onTap});

  final String initials;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Buka profil',
      child: PressableScale(
        onTap: onTap,
        scale: 0.93,
        child: Container(
          width: 46,
          height: 46,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: AppColors.sunsetGradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            shape: BoxShape.circle,
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: AppColors.clayShadow,
                offset: Offset(0, 6),
                blurRadius: 12,
                spreadRadius: -3,
              ),
            ],
          ),
          child: Center(
            child: Text(
              initials,
              style: AppTextStyles.subtitle.copyWith(
                color: AppColors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
