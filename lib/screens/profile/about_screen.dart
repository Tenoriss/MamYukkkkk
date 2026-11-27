import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/core/theme/app_colors.dart';
import 'package:mamyukk/core/theme/app_text_styles.dart';
import 'package:mamyukk/core/theme/clay.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/widgets/clay_card.dart';
import 'package:mamyukk/widgets/clay_icon_button.dart';
import 'package:mamyukk/widgets/illustration.dart';
import 'package:mamyukk/widgets/info_note.dart';
import 'package:mamyukk/widgets/screen_background.dart';

/// Halaman "Tentang Mamyukk".
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const List<String> _features = <String>[
    'Penemuan warung terdekat dengan perhitungan Haversine',
    'Pencarian lokal, filter kategori & harga, sorting jarak',
    'Favorit tersimpan lokal (SharedPreferences)',
    'Detail warung + petunjuk arah ke Google Maps',
    'Mode Tanggal Tua untuk rekomendasi hemat',
    'Form tambah warung dengan validasi frontend',
  ];

  static const List<String> _packages = <String>[
    'provider — state management',
    'geolocator — izin & posisi GPS',
    'shared_preferences — favorit & preferensi lokal',
    'google_maps_flutter — peta interaktif (opsional, butuh API key)',
    'url_launcher — petunjuk arah',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: ScreenBackground(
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
                  Text('Tentang Mamyukk', style: AppTextStyles.h2),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Center(
                child: ClayIllustration(asset: AppAssets.mascot, height: 160),
              ),
              const SizedBox(height: AppSpacing.md),
              Center(
                child: Column(
                  children: <Widget>[
                    Text(AppConstants.appName, style: AppTextStyles.h1),
                    Text(
                      AppConstants.tagline,
                      style: AppTextStyles.subtitle.copyWith(
                        color: AppColors.primaryDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Versi ${AppConstants.appVersion} · ${AppConstants.phaseLabel}',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              ClayCard(
                radius: AppRadius.lg,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('Apa itu Mamyukk?', style: AppTextStyles.h3),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Mamyukk membantu mahasiswa, anak kos, dan anak muda menemukan '
                      'warung makan di sekitar mereka — lengkap dengan harga, jarak, '
                      'jam buka, dan rekomendasi hemat.',
                      style: AppTextStyles.body,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text('Fitur Fase 1', style: AppTextStyles.label),
                    const SizedBox(height: 6),
                    for (final String feature in _features)
                      _Bullet(text: feature),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              ClayCard(
                radius: AppRadius.lg,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('Dibangun dengan', style: AppTextStyles.h3),
                    const SizedBox(height: 6),
                    for (final String package in _packages)
                      _Bullet(text: package),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Font: Plus Jakarta Sans (SIL Open Font License). '
                      'Ilustrasi: aset clay 3D khusus untuk project ini.',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              ClayCard(
                radius: AppRadius.lg,
                color: AppColors.mintSoft,
                depth: ClayDepth.flat,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('Rencana Fase 2', style: AppTextStyles.h3),
                    const SizedBox(height: 6),
                    Text(
                      'Backend PHP native + MySQL, REST API, autentikasi, upload foto, '
                      'dan verifikasi data warung. Struktur model & repository sudah '
                      'disiapkan agar UI tidak perlu dirombak.',
                      style: AppTextStyles.body,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              const InfoNote(
                text:
                    'Aplikasi ini masih tahap frontend (Fase backend belum dimulai). '
                    'Seluruh data warung adalah contoh dan belum terverifikasi.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Padding(
            padding: EdgeInsets.only(top: 3, right: 8),
            child: Icon(
              Icons.check_circle_rounded,
              size: 14,
              color: AppColors.mintDeep,
            ),
          ),
          Expanded(child: Text(text, style: AppTextStyles.body)),
        ],
      ),
    );
  }
}
