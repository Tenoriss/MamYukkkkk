import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/core/theme/app_colors.dart';
import 'package:mamyukk/core/theme/app_text_styles.dart';
import 'package:mamyukk/core/theme/clay.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/core/utils/formatters.dart';
import 'package:mamyukk/core/utils/navigation.dart';
import 'package:mamyukk/models/food_category.dart';
import 'package:mamyukk/models/warung.dart';
import 'package:mamyukk/providers/warung_provider.dart';
import 'package:mamyukk/widgets/badges.dart';
import 'package:mamyukk/widgets/category_chip.dart';
import 'package:mamyukk/widgets/clay_button.dart';
import 'package:mamyukk/widgets/clay_card.dart';
import 'package:mamyukk/widgets/clay_icon_button.dart';
import 'package:mamyukk/widgets/empty_state.dart';
import 'package:mamyukk/widgets/food_card.dart';
import 'package:mamyukk/widgets/illustration.dart';
import 'package:mamyukk/widgets/info_note.dart';
import 'package:mamyukk/widgets/screen_background.dart';
import 'package:provider/provider.dart';

/// Mode Tanggal Tua: rekomendasi makanan hemat sesuai budget harian.
class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  static const List<int> _budgetOptions = <int>[8000, 10000, 15000, 20000];
  int _budget = 10000;
  FoodCategory _category = FoodCategory.all;

  @override
  Widget build(BuildContext context) {
    final WarungProvider provider = context.watch<WarungProvider>();
    final List<Warung> items = provider.forBudget(
      _budget,
      category: _category,
      limit: 20,
    );
    final Warung? best = items.isEmpty
        ? null
        : items.reduce((Warung a, Warung b) => a.rating >= b.rating ? a : b);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: ScreenBackground(
        gradientColors: const <Color>[Color(0xFFFFE6CE), AppColors.background],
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
                    onTap: () => Navigator.of(context).maybePop(),
                    tooltip: 'Kembali',
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('Mode Tanggal Tua', style: AppTextStyles.h2),
                        Text(
                          'Hemat tapi tetap enak',
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                  const NoteBadge(
                    label: 'HEMAT',
                    icon: Icons.savings_rounded,
                    background: AppColors.mintSoft,
                    foreground: AppColors.mintDeep,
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
                  colors: <Color>[AppColors.brown, Color(0xFF6B5347)],
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: <Widget>[
                    Positioned(
                      right: -10,
                      bottom: -14,
                      child: ClayIllustration(
                        asset: 'assets/images/onboarding_budget.png',
                        height: 150,
                      ),
                    ),
                    // Scrim gradien: teks tetap kontras di atas ilustrasi
                    // tanpa mengecilkan gambar (aman untuk text scale besar).
                    const Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            stops: <double>[0, 0.52, 0.86],
                            colors: <Color>[
                              AppColors.brown,
                              Color(0xF246352D),
                              Color(0x0046352D),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Padding ini yang menentukan tinggi kartu (bukan angka
                    // mati), jadi teks panjang / text scale besar tidak overflow.
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 168),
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
                              'Dompet tipis?\nTenang, masih bisa makan enak.',
                              style: AppTextStyles.h2.copyWith(
                                color: AppColors.background,
                                fontSize: 18,
                                height: 1.22,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              'Pilih budget harianmu, Mamyukk carikan yang termurah.',
                              style: AppTextStyles.caption.copyWith(
                                color: const Color(0xFFEADED4),
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text('Budget sekali makan', style: AppTextStyles.label),
              const SizedBox(height: AppSpacing.sm),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.hardEdge,
                  padding: const EdgeInsets.only(top: 3),
                  itemCount: _budgetOptions.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: AppSpacing.sm),
                  itemBuilder: (BuildContext context, int index) {
                    final int option = _budgetOptions[index];
                    return FilterChipClay(
                      label: '≤ Rp ${Formatters.rupiahCompact(option)}',
                      icon: Icons.payments_rounded,
                      selected: _budget == option,
                      onTap: () => setState(() => _budget = option),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('Kategori makanan', style: AppTextStyles.label),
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
                color: AppColors.butterSoft,
                depth: ClayDepth.flat,
                child: Row(
                  children: <Widget>[
                    const Icon(
                      Icons.local_dining_rounded,
                      size: 18,
                      color: AppColors.primaryDark,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        items.isEmpty
                            ? 'Belum ada ${_category == FoodCategory.all ? 'warung' : _category.label.toLowerCase()} '
                                  'di bawah ${Formatters.rupiah(_budget)}'
                            : '${items.length} warung di bawah ${Formatters.rupiah(_budget)} · '
                                  'termurah mulai ${Formatters.rupiah(items.first.priceMin)}',
                        style: AppTextStyles.captionStrong,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              if (best != null) ...<Widget>[
                Text('Paling worth it', style: AppTextStyles.h3),
                const SizedBox(height: AppSpacing.sm),
                ClayCard(
                  radius: AppRadius.lg,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  color: AppColors.mintSoft,
                  depth: ClayDepth.flat,
                  onTap: () => AppNavigation.openWarungDetail(context, best),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          const NoteBadge(
                            label: 'REKOMENDASI',
                            icon: Icons.workspace_premium_rounded,
                            background: AppColors.white,
                            foreground: AppColors.mintDeep,
                          ),
                          const Spacer(),
                          RatingLabel(
                            rating: best.rating,
                            reviewCount: best.reviewCount,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(best.name, style: AppTextStyles.h3),
                      const SizedBox(height: 2),
                      Text(
                        best.address,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      // Wrap agar harga/jarak/status turun baris saat sempit.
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
                          OpenStatusBadge(isOpen: best.isOpenNow),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
              ],
              Text('Semua pilihan hemat', style: AppTextStyles.h3),
              const SizedBox(height: AppSpacing.sm),
              if (items.isEmpty)
                EmptyState(
                  title: 'Budget terlalu ketat',
                  message:
                      'Coba naikkan budget ke ${Formatters.rupiah(_budgetOptions.last)} untuk melihat lebih banyak warung.',
                  asset: AppAssets.mascot,
                  actionLabel: 'Naikkan budget',
                  actionIcon: Icons.trending_up_rounded,
                  onAction: () => setState(() => _budget = _budgetOptions.last),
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
                icon: Icons.lightbulb_outline_rounded,
                text:
                    'Tips tanggal tua: pilih warung dengan porsi besar, air minum gratis, '
                    'dan harga di bawah Rp 10 rb. Data warung masih contoh (mock).',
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
