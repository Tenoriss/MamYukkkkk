import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/core/theme/app_colors.dart';
import 'package:mamyukk/core/theme/app_text_styles.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/core/utils/formatters.dart';
import 'package:mamyukk/core/utils/navigation.dart';
import 'package:mamyukk/models/warung.dart';
import 'package:mamyukk/providers/warung_provider.dart';
import 'package:mamyukk/widgets/app_loading.dart';
import 'package:mamyukk/widgets/badges.dart';
import 'package:mamyukk/widgets/clay_card.dart';
import 'package:mamyukk/widgets/food_card.dart';
import 'package:mamyukk/widgets/info_note.dart';
import 'package:mamyukk/widgets/section_header.dart';
import 'package:mamyukk/widgets/warung_image.dart';
import 'package:provider/provider.dart';

/// Section "Di sekitarmu": 3 warung terdekat (jarak Haversine).
class NearbySection extends StatelessWidget {
  const NearbySection({required this.onSeeAll, super.key});

  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    final WarungProvider provider = context.watch<WarungProvider>();

    if (provider.isLoading) {
      return const Column(children: <Widget>[SkeletonCard(), SkeletonCard()]);
    }

    final List<Warung> items = provider.nearby(limit: 3);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SectionHeader(
          title: 'Di sekitarmu',
          subtitle: provider.origin == null
              ? 'Aktifkan lokasi untuk menghitung jarak'
              : 'Urut dari yang paling dekat',
          actionLabel: 'Lihat semua',
          onAction: onSeeAll,
          icon: Icons.near_me_rounded,
        ),
        const SizedBox(height: AppSpacing.md),
        if (items.isEmpty)
          const InfoNote(
            text: 'Belum ada warung untuk ditampilkan di sekitar lokasi ini.',
          )
        else
          for (int i = 0; i < items.length; i++) ...<Widget>[
            FoodCard(
              warung: items[i],
              onTap: () => AppNavigation.openWarungDetail(context, items[i]),
            ),
            if (i != items.length - 1) const SizedBox(height: AppSpacing.md),
          ],
      ],
    );
  }
}

/// Rail "Rekomendasi buat kamu" (horizontal, card vertikal).
class RecommendedRail extends StatelessWidget {
  const RecommendedRail({required this.onSeeAll, super.key});

  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    final WarungProvider provider = context.watch<WarungProvider>();
    final List<Warung> items = provider.recommendedTop(limit: 6);

    if (items.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SectionHeader(
          title: 'Rekomendasi buat kamu',
          subtitle: 'Rating tinggi dari pengunjung',
          actionLabel: 'Lihat semua',
          onAction: onSeeAll,
          icon: Icons.auto_awesome_rounded,
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          height: 214,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.zero,
            itemCount: items.length,
            clipBehavior: Clip.none,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
            itemBuilder: (BuildContext context, int index) {
              final Warung warung = items[index];
              return FoodCard(
                warung: warung,
                layout: FoodCardLayout.vertical,
                width: 186,
                onTap: () => AppNavigation.openWarungDetail(context, warung),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Rail "Hemat buat anak kos" (tile kecil, fokus harga).
class BudgetRail extends StatelessWidget {
  const BudgetRail({required this.maxPrice, super.key});

  final int maxPrice;

  @override
  Widget build(BuildContext context) {
    final WarungProvider provider = context.watch<WarungProvider>();
    final List<Warung> items = provider.forBudget(maxPrice, limit: 6);

    if (items.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SectionHeader(
          title: 'Ramah kantong',
          subtitle: 'Harga mulai di bawah ${Formatters.rupiah(maxPrice)}',
          actionLabel: 'Mode hemat',
          onAction: () => AppNavigation.openBudgetMode(context),
          icon: Icons.savings_rounded,
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          height: 92,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            clipBehavior: Clip.none,
            separatorBuilder: (_, _) =>
                const SizedBox(width: AppSpacing.sm + 2),
            itemBuilder: (BuildContext context, int index) {
              final Warung warung = items[index];
              return _BudgetTile(warung: warung);
            },
          ),
        ),
      ],
    );
  }
}

class _BudgetTile extends StatelessWidget {
  const _BudgetTile({required this.warung});

  final Warung warung;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      child: ClayCard(
        padding: const EdgeInsets.all(AppSpacing.sm),
        radius: AppRadius.md,
        onTap: () => AppNavigation.openWarungDetail(context, warung),
        child: Row(
          children: <Widget>[
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.xs),
              child: WarungImage(warung: warung, width: 62, height: 62),
            ),
            const SizedBox(width: AppSpacing.sm + 2),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    warung.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodyStrong,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Mulai ${Formatters.rupiah(warung.priceMin)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.priceSmall,
                  ),
                  const SizedBox(height: 4),
                  if (warung.hasDistance)
                    DistanceChip(label: warung.distanceLabel)
                  else
                    Text(warung.categoryLabel, style: AppTextStyles.caption),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Catatan kaki Home (disclaimer data contoh + versi).
class HomeFooter extends StatelessWidget {
  const HomeFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        const InfoNote(
          text:
              'Semua warung di aplikasi ini masih data contoh untuk pengembangan dan belum diverifikasi. '
              'Harga dapat berbeda di lokasi.',
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'Mamyukk · ${AppConstants.phaseLabel} · dibuat untuk mahasiswa & anak kos',
          textAlign: TextAlign.center,
          style: AppTextStyles.micro.copyWith(color: AppColors.muted),
        ),
      ],
    );
  }
}
