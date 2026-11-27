import 'package:mamyukk/core/ui.dart';

/// Data satu halaman onboarding.
@immutable
class OnboardingSlide {
  const OnboardingSlide({
    required this.asset,
    required this.title,
    required this.description,
    required this.accent,
    required this.badge,
  });

  final String asset;
  final String title;
  final String description;
  final Color accent;
  final String badge;
}

/// Tiga slide perkenalan Mamyukk.
const List<OnboardingSlide> onboardingSlides = <OnboardingSlide>[
  OnboardingSlide(
    asset: 'assets/images/onboarding_nearby.png',
    title: 'Temukan warung terdekat',
    description:
        'Aktifkan lokasi dan lihat warung makan di sekitarmu lengkap dengan jarak, harga, dan status buka.',
    accent: Color(0xFFFF784F),
    badge: 'Sekitar kamu',
  ),
  OnboardingSlide(
    asset: 'assets/images/onboarding_budget.png',
    title: 'Cari sesuai budget',
    description:
        'Filter harga, temukan menu hemat, dan pakai Mode Tanggal Tua saat dompet sedang tipis.',
    accent: Color(0xFFF2B33D),
    badge: 'Ramah kantong',
  ),
  OnboardingSlide(
    asset: 'assets/images/onboarding_explore.png',
    title: 'Jelajahi kuliner sekitar',
    description:
        'Simpan favorit, intip lokasi warung di peta, dan tambahkan warung langgananmu sendiri.',
    accent: Color(0xFF5CA673),
    badge: 'Eksplorasi',
  ),
];
