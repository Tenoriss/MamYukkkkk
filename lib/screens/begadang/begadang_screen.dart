import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/core/theme/app_colors.dart';
import 'package:mamyukk/core/theme/app_text_styles.dart';
import 'package:mamyukk/core/theme/clay.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/core/utils/navigation.dart';
import 'package:mamyukk/models/food_category.dart';
import 'package:mamyukk/models/warung.dart';
import 'package:mamyukk/providers/profile_provider.dart';
import 'package:mamyukk/providers/warung_provider.dart';
import 'package:mamyukk/widgets/badges.dart';
import 'package:mamyukk/widgets/category_chip.dart';
import 'package:mamyukk/widgets/clay_button.dart';
import 'package:mamyukk/widgets/clay_card.dart';
import 'package:mamyukk/widgets/clay_icon_button.dart';
import 'package:mamyukk/widgets/clay_toggle.dart';
import 'package:mamyukk/widgets/empty_state.dart';
import 'package:mamyukk/widgets/food_card.dart';
import 'package:mamyukk/widgets/illustration.dart';
import 'package:mamyukk/widgets/info_note.dart';
import 'package:mamyukk/widgets/screen_background.dart';
import 'package:provider/provider.dart';

/// Mode Begadang: rekomendasi warung yang buka malam (21:00 – 04:00 pagi)
/// dengan tema gelap Claymorphism yang aktif otomatis.
class BegadangScreen extends StatefulWidget {
  const BegadangScreen({super.key});

  @override
  State<BegadangScreen> createState() => _BegadangScreenState();
}

class _BegadangScreenState extends State<BegadangScreen> {
  bool _lateNightOnly = false;
  FoodCategory _category = FoodCategory.all;

  @override
  void initState() {
    super.initState();
    // Saat masuk ke Mode Begadang, otomatis aktifkan mode gelap.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ProfileProvider>().setBegadangMode(true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final WarungProvider provider = context.watch<WarungProvider>();
    final ProfileProvider profile = context.watch<ProfileProvider>();
    final List<Warung> items = provider.forBegadang(
      category: _category,
      lateNightOnly: _lateNightOnly,
      limit: 20,
    );
    final Warung? best = items.isEmpty
        ? null
        : items.reduce((Warung a, Warung b) => a.rating >= b.rating ? a : b);

    return Scaffold(
      backgroundColor: AppColors.nightBackground,
      body: ScreenBackground(
        gradientColors: AppColors.nightGradient,
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenX,
              AppSpacing.sm,
              AppSpacing.screenX,
              AppSpacing.xxl,
            ),
            children: <Widget>[
              Row(
                children: <Widget>[
                  ClayIconButton(
                    icon: Icons.arrow_back_rounded,
                    background: AppColors.nightCard,
                    foreground: AppColors.nightText,
                    onTap: () => Navigator.of(context).maybePop(),
                    tooltip: 'Kembali',
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Mode Begadang',
                          style: AppTextStyles.h2.copyWith(
                            color: AppColors.nightText,
                          ),
                        ),
                        Text(
                          'Kuliner malam 21.00 – 04.00 · Mode gelap otomatis',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.nightSubtext,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const NoteBadge(
                    label: '21.00–04.00',
                    icon: Icons.nightlight_round,
                    background: AppColors.nightElevated,
                    foreground: AppColors.butter,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              ClayCard(
                padding: EdgeInsets.zero,
                radius: AppRadius.xl,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[Color(0xFF34241E), Color(0xFF4F362B)],
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: <Widget>[
                    Positioned(
                      right: -8,
                      bottom: -10,
                      child: const ClayIllustration(
                        asset: AppAssets.mascot,
                        height: 146,
                      ),
                    ),
                    const Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            stops: <double>[0, 0.56, 0.88],
                            colors: <Color>[
                              Color(0xFF34241E),
                              Color(0xE634241E),
                              Color(0x0034241E),
                            ],
                          ),
                        ),
                      ),
                    ),
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 176),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg,
                          AppSpacing.lg,
                          96,
                          AppSpacing.lg,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              'Begadang nugas malam?\nWarung malam siap nemenin.',
                              style: AppTextStyles.h2.copyWith(
                                color: AppColors.nightText,
                                fontSize: 18,
                                height: 1.22,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              'Otomatis beralih ke mode gelap pada jam 21.00 – 04.00 pagi agar mata tetap nyaman.',
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.nightSubtext,
                                height: 1.45,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Row(
                              children: <Widget>[
                                ClayToggle(
                                  value: profile.begadangMode,
                                  semanticLabel: 'Mode gelap begadang',
                                  onChanged: (bool val) =>
                                      profile.setBegadangMode(val),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Text(
                                    profile.begadangMode
                                        ? 'Mode gelap aktif (21.00–04.00)'
                                        : 'Mode gelap nonaktif',
                                    style: AppTextStyles.captionStrong.copyWith(
                                      color: AppColors.butter,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                'Jam operasional malam',
                style: AppTextStyles.label.copyWith(color: AppColors.nightText),
              ),
              const SizedBox(height: AppSpacing.sm),
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.hardEdge,
                  padding: const EdgeInsets.only(top: 3),
                  children: <Widget>[
                    FilterChipClay(
                      label: 'Buka malam (21.00 – 04.00)',
                      icon: Icons.nightlight_round,
                      selected: !_lateNightOnly,
                      onTap: () => setState(() => _lateNightOnly = false),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    FilterChipClay(
                      label: 'Larut malam / dini hari (≥ 23.00)',
                      icon: Icons.bedtime_rounded,
                      selected: _lateNightOnly,
                      onTap: () => setState(() => _lateNightOnly = true),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Kategori makanan',
                style: AppTextStyles.label.copyWith(color: AppColors.nightText),
              ),
              const SizedBox(height: AppSpacing.sm),
              SizedBox(
                height: 52,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.hardEdge,
                  padding: const EdgeInsets.only(top: 3),
                  itemCount: FoodCategory.filters.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: AppSpacing.sm),
                  itemBuilder: (BuildContext context, int index) {
                    final FoodCategory category = FoodCategory.filters[index];
                    return CategoryChip(
                      category: category,
                      compact: true,
                      selected: _category == category,
                      onTap: () => setState(() => _category = category),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              ClayCard(
                padding: const EdgeInsets.all(AppSpacing.md),
                radius: AppRadius.md,
                color: AppColors.nightCard,
                depth: ClayDepth.soft,
                child: Row(
                  children: <Widget>[
                    const Icon(
                      Icons.nights_stay_rounded,
                      size: 18,
                      color: AppColors.butter,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        items.isEmpty
                            ? 'Belum ada warung malam untuk kategori ini'
                            : '${items.length} warung buka di jam begadang (21.00 – 04.00 pagi)',
                        style: AppTextStyles.captionStrong.copyWith(
                          color: AppColors.nightText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              if (best != null) ...<Widget>[
                Text(
                  'Paling pas buat begadang',
                  style: AppTextStyles.h3.copyWith(color: AppColors.nightText),
                ),
                const SizedBox(height: AppSpacing.sm),
                ClayCard(
                  radius: AppRadius.lg,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  color: AppColors.nightCard,
                  depth: ClayDepth.soft,
                  onTap: () => AppNavigation.openWarungDetail(context, best),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          const NoteBadge(
                            label: 'FAVORIT MALAM',
                            icon: Icons.nightlight_round,
                            background: AppColors.nightElevated,
                            foreground: AppColors.butter,
                          ),
                          const Spacer(),
                          RatingLabel(
                            rating: best.rating,
                            reviewCount: best.reviewCount,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        best.name,
                        style: AppTextStyles.h3.copyWith(
                          color: AppColors.nightText,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${best.address} · Buka ${best.hoursLabel}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.nightSubtext,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          PriceTag(
                            min: best.priceMin,
                            max: best.priceMax,
                            compact: true,
                          ),
                          if (best.hasDistance)
                            DistanceChip(label: best.distanceLabel),
                          NoteBadge(
                            label: best.hoursLabel,
                            icon: Icons.access_time_filled_rounded,
                            background: AppColors.nightElevated,
                            foreground: AppColors.mint,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
              ],
              Text(
                'Semua warung buka malam',
                style: AppTextStyles.h3.copyWith(color: AppColors.nightText),
              ),
              const SizedBox(height: AppSpacing.sm),
              if (items.isEmpty)
                EmptyState(
                  title: 'Belum ada warung malam di kategori ini',
                  message:
                      'Coba pilih kategori "Semua" untuk melihat seluruh warung yang buka pada jam 21.00 – 04.00 pagi.',
                  asset: AppAssets.mascot,
                  actionLabel: 'Tampilkan semua',
                  actionIcon: Icons.refresh_rounded,
                  onAction: () => setState(() {
                    _category = FoodCategory.all;
                    _lateNightOnly = false;
                  }),
                )
              else
                for (int i = 0; i < items.length; i++) ...<Widget>[
                  FoodCard(
                    warung: items[i],
                    onTap: () =>
                        AppNavigation.openWarungDetail(context, items[i]),
                  ),
                  if (i != items.length - 1)
                    const SizedBox(height: AppSpacing.md),
                ],
              const SizedBox(height: AppSpacing.xl),
              const InfoNote(
                icon: Icons.nightlight_round,
                text:
                    'Mode Begadang otomatis mengaktifkan tampilan gelap pada '
                    'jam 21.00 – 04.00 pagi dengan tetap mempertahankan gaya Claymorphism.',
              ),
              const SizedBox(height: AppSpacing.md),
              ClayButton(
                label: 'Kembali ke Home',
                icon: Icons.home_rounded,
                variant: ClayButtonVariant.secondary,
                size: ClayButtonSize.medium,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
