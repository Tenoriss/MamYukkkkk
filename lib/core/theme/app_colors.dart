import 'package:mamyukk/core/ui.dart';

/// Palet warna Mamyukk (single source of truth).
///
/// Warna transparan ditulis sebagai konstanta ARGB (0xAARRGGBB) agar tidak
/// memakai API `withOpacity` yang sudah usang di Flutter terbaru.
abstract final class AppColors {
  // --- Palet utama ---
  static const Color primary = Color(0xFFFF784F);
  static const Color background = Color(0xFFFFF4E8);
  static const Color peach = Color(0xFFFFD8C2);
  static const Color mint = Color(0xFFA9D9B3);
  static const Color butter = Color(0xFFFFE08A);
  static const Color brown = Color(0xFF46352D);
  static const Color white = Color(0xFFFFFFFF);
  static const Color muted = Color(0xFF9B8E83);

  // --- Turunan ---
  static const Color primaryDark = Color(0xFFE85F35);
  static const Color primaryDeep = Color(0xFFC9481F);
  static const Color brownSoft = Color(0xFF6B5A50);
  static const Color creamDeep = Color(0xFFFFEBDA);
  static const Color hairline = Color(0xFFF1E0D0);
  static const Color mintDeep = Color(0xFF5CA673);
  static const Color danger = Color(0xFFD9533B);
  static const Color dangerSoft = Color(0xFFFDECE7);
  static const Color surface = white;

  // Permukaan bernuansa
  static const Color peachSoft = Color(0xFFFFF0E6);
  static const Color mintSoft = Color(0xFFF0F8F1);
  static const Color butterSoft = Color(0xFFFFF8E3);

  // --- Overlay / clay ---
  static const Color clayShadow = Color(0x2E6B4A34); // ~18%
  static const Color clayShadowSoft = Color(0x1F6B4A34); // ~12%
  static const Color clayShadowStrong = Color(0x3D6B4A34); // ~24%
  static const Color clayHighlight = Color(0x8CFFFFFF); // ~55%
  static const Color innerHighlight = Color(0x2EFFFFFF); // ~18%
  static const Color innerShadow = Color(0x14000000); // ~8%
  static const Color scrim = Color(0x5946352D); // ~35%
  static const Color transparent = Color(0x00000000);

  // --- Gradien ---
  static const List<Color> warmGradient = <Color>[
    Color(0xFFFFF4E8),
    Color(0xFFFFFAF4),
  ];
  static const List<Color> bannerGradient = <Color>[peach, butter];
  static const List<Color> sunsetGradient = <Color>[Color(0xFFFF9E73), primary];
  static const List<Color> mintGradient = <Color>[Color(0xFFC7E8CD), mint];

  // --- Mode Begadang (Dark Claymorphism 21:00 – 04:00) ---
  static const Color nightBackground = Color(0xFF231A16);
  static const Color nightSurface = Color(0xFF312520);
  static const Color nightCard = Color(0xFF3A2C26);
  static const Color nightElevated = Color(0xFF47362E);
  static const Color nightText = Color(0xFFFFF4E8);
  static const Color nightSubtext = Color(0xFFD7C3B5);
  static const Color nightHairline = Color(0xFF4A3931);
  static const List<Color> nightGradient = <Color>[
    Color(0xFF1D1512),
    Color(0xFF281E1A),
  ];
  static const List<Color> begadangBannerGradient = <Color>[
    Color(0xFF342520),
    Color(0xFF4B342B),
  ];
}
