import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/core/theme/app_colors.dart';
import 'package:mamyukk/core/ui.dart';

/// Tingkat kedalaman (extrusi) clay.
enum ClayDepth {
  /// Datar — tanpa bayangan (dipakai hemat agar layar tidak "berat").
  flat,

  /// Timbul halus — kartu konten.
  soft,

  /// Timbul jelas — tombol utama, bottom nav, chip aktif.
  raised,

  /// Tertekan / cekung — search field & state tombol ditekan.
  pressed,
}

/// Helper dekorasi claymorphism.
///
/// Prinsip: permukaan lembut dengan highlight di kiri-atas, bayangan lembut di
/// bawah, dan radius konsisten. Efek dibatasi maksimal 3 shadow agar tetap
/// ringan di perangkat low-end.
abstract final class Clay {
  static const List<BoxShadow> _flat = <BoxShadow>[];

  static const List<BoxShadow> _soft = <BoxShadow>[
    BoxShadow(
      color: AppColors.clayShadowSoft,
      offset: Offset(0, 6),
      blurRadius: 14,
      spreadRadius: -2,
    ),
    BoxShadow(
      color: AppColors.clayHighlight,
      offset: Offset(-2, -2),
      blurRadius: 6,
    ),
  ];

  static const List<BoxShadow> _raised = <BoxShadow>[
    BoxShadow(
      color: AppColors.clayShadow,
      offset: Offset(0, 10),
      blurRadius: 18,
      spreadRadius: -4,
    ),
    BoxShadow(
      color: AppColors.clayShadowSoft,
      offset: Offset(0, 3),
      blurRadius: 6,
      spreadRadius: -1,
    ),
    BoxShadow(
      color: AppColors.clayHighlight,
      offset: Offset(-2, -3),
      blurRadius: 8,
    ),
  ];

  static const List<BoxShadow> _pressed = <BoxShadow>[
    BoxShadow(
      color: AppColors.clayShadowSoft,
      offset: Offset(0, 2),
      blurRadius: 4,
      spreadRadius: -1,
    ),
  ];

  static List<BoxShadow> shadows(ClayDepth depth) {
    switch (depth) {
      case ClayDepth.flat:
        return _flat;
      case ClayDepth.soft:
        return _soft;
      case ClayDepth.raised:
        return _raised;
      case ClayDepth.pressed:
        return _pressed;
    }
  }

  /// Gradien highlight lembut: membuat permukaan terasa "empuk".
  static Gradient _surfaceGradient(Color color, {required bool inset}) {
    final Color light = Color.lerp(color, AppColors.white, 0.30) ?? color;
    final Color dark = Color.lerp(color, AppColors.brown, 0.09) ?? color;
    if (inset) {
      return LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[dark, color, light],
        stops: const <double>[0, 0.5, 1],
      );
    }
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: <Color>[light, color],
      stops: const <double>[0, 0.68],
    );
  }

  /// Dekorasi clay siap pakai.
  static BoxDecoration decoration({
    Color color = AppColors.white,
    double radius = AppRadius.lg,
    ClayDepth depth = ClayDepth.soft,
    Gradient? gradient,
    BoxBorder? border,
    bool inset = false,
  }) {
    final bool pressed = inset || depth == ClayDepth.pressed;
    final bool useGradient =
        gradient != null || depth != ClayDepth.flat || inset;
    return BoxDecoration(
      color: useGradient ? null : color,
      gradient:
          gradient ??
          (useGradient ? _surfaceGradient(color, inset: pressed) : null),
      borderRadius: BorderRadius.circular(radius),
      border: border,
      boxShadow: pressed ? _pressed : shadows(depth),
    );
  }

  /// Dekorasi "inset" untuk input (search field, text field form).
  static BoxDecoration inset({
    Color color = AppColors.white,
    double radius = AppRadius.md,
    BoxBorder? border,
  }) {
    return decoration(
      color: color,
      radius: radius,
      depth: ClayDepth.pressed,
      inset: true,
      border:
          border ??
          Border.all(
            color:
                Color.lerp(color, AppColors.brown, 0.06) ?? AppColors.hairline,
          ),
    );
  }
}
