import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/core/theme/app_colors.dart';
import 'package:mamyukk/core/theme/app_text_styles.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/core/utils/navigation.dart';
import 'package:mamyukk/models/warung.dart';
import 'package:mamyukk/widgets/clay_card.dart';
import 'package:mamyukk/widgets/info_note.dart';
import 'package:mamyukk/widgets/pressable.dart';

/// Placeholder jujur saat Google Maps API key belum tersedia.
///
/// Sengaja TIDAK menggambar peta palsu: yang ditampilkan adalah penjelasan
/// konfigurasi + daftar koordinat warung supaya data tetap bisa diperiksa.
class MapSetupPlaceholder extends StatelessWidget {
  const MapSetupPlaceholder({
    required this.warungs,
    this.onSelect,
    this.selectedId,
    super.key,
  });

  final List<Warung> warungs;

  /// Dipanggil saat baris koordinat dipilih (meniru pemilihan marker).
  final ValueChanged<Warung>? onSelect;

  /// Warung yang sedang dipilih (kartu info bawah).
  final String? selectedId;

  static const String _command =
      'flutter run --dart-define=GOOGLE_MAPS_API_KEY=API_KEY_KAMU';

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenX,
        AppSpacing.md,
        AppSpacing.screenX,
        AppSpacing.bottomNavInset,
      ),
      children: <Widget>[
        Text('Peta warung', style: AppTextStyles.h1),
        Text(
          'Titik lokasi warung di sekitar kamu',
          style: AppTextStyles.caption,
        ),
        const SizedBox(height: AppSpacing.lg),
        ClayCard(
          radius: AppRadius.lg,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.peachSoft,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: const Icon(
                      Icons.map_rounded,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Google Maps belum aktif',
                          style: AppTextStyles.h3,
                        ),
                        Text(
                          'API key belum dikonfigurasi',
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Peta interaktif memakai plugin google_maps_flutter dan '
                'membutuhkan API key. Tanpa key, Mamyukk tidak menampilkan '
                'peta tiruan — hanya data koordinat asli dari mock data.',
                style: AppTextStyles.body,
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Langkah mengaktifkan', style: AppTextStyles.label),
              const SizedBox(height: 6),
              const _Step(
                index: 1,
                text:
                    'Aktifkan "Maps SDK for Android" di Google Cloud Console, lalu buat API key.',
              ),
              const _Step(
                index: 2,
                text: 'Jalankan aplikasi dengan API key lewat --dart-define:',
              ),
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 6, bottom: 6),
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.brown,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: const SelectableText(
                  _command,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11.5,
                    height: 1.5,
                    color: AppColors.butter,
                  ),
                ),
              ),
              const _Step(
                index: 3,
                text:
                    'Alternatif: isi variabel MAPS_API_KEY di android/local.properties (lihat README).',
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'Daftar koordinat (${warungs.length} warung)',
          style: AppTextStyles.h3,
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final Warung warung in warungs)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: PressableScale(
              onTap: () => onSelect?.call(warung),
              scale: 0.98,
              child: ClayCard(
                padding: const EdgeInsets.all(AppSpacing.md),
                radius: AppRadius.md,
                color: warung.id == selectedId
                    ? AppColors.peachSoft
                    : AppColors.white,
                child: Row(
                  children: <Widget>[
                    Icon(
                      warung.id == selectedId
                          ? Icons.place_rounded
                          : Icons.place_outlined,
                      size: 16,
                      color: AppColors.primaryDark,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(warung.name, style: AppTextStyles.bodyStrong),
                          Text(
                            '${warung.latitude.toStringAsFixed(4)}, '
                            '${warung.longitude.toStringAsFixed(4)} · '
                            '${warung.hasDistance ? warung.distanceLabel : 'jarak belum dihitung'}',
                            style: AppTextStyles.caption,
                          ),
                        ],
                      ),
                    ),
                    if (onSelect != null)
                      PressableScale(
                        onTap: () =>
                            AppNavigation.openWarungDetail(context, warung),
                        child: const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.muted,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: AppSpacing.md),
        const InfoNote(
          text:
              'Data di atas berasal dari mock data Purwokerto dan belum terverifikasi.',
        ),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.index, required this.text});

  final int index;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 18,
            height: 18,
            margin: const EdgeInsets.only(top: 1, right: AppSpacing.sm),
            decoration: const BoxDecoration(
              color: AppColors.peach,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$index',
                style: AppTextStyles.micro.copyWith(color: AppColors.brown),
              ),
            ),
          ),
          Expanded(child: Text(text, style: AppTextStyles.caption)),
        ],
      ),
    );
  }
}
