import 'dart:async';

import 'package:flutter/services.dart';
import 'package:mamyukk/core/constants/app_constants.dart';

/// Layanan efek suara untuk animasi logo 3D Claymorphism di Splash Screen.
///
/// Menggabungkan aset audio `assets/audio/splash_logo_chime.wav` (Clay Pop +
/// Marimba Chime hangat) dengan umpan balik suara sistem & getaran halus yang
/// disinkronkan dengan ritme pantulan (`easeOutBack`) maskot Mamyukk.
class SplashSoundService {
  SplashSoundService._();

  static final SplashSoundService instance = SplashSoundService._();

  static const MethodChannel _audioChannel = MethodChannel(
    'mamyukk/splash_audio',
  );

  bool _soundEnabled = true;
  bool get soundEnabled => _soundEnabled;

  void setSoundEnabled(bool enabled) {
    _soundEnabled = enabled;
  }

  /// Memutar efek suara "Clay Pop & Marimba Chime" saat logo Mamyukk muncul.
  Future<void> playSplashLogoChime() async {
    if (!_soundEnabled) return;

    // 1. Coba putar aset WAV melalui channel platform bila tersedia
    try {
      await _audioChannel.invokeMethod<void>('playAsset', <String, String>{
        'asset': AppAssets.splashLogoSound,
      });
    } catch (_) {
      // Fallback aman pada perangkat/pengujian tanpa plugin audio native
    }

    // 2. Sinkronkan umpan balik suara sistem & haptic lembut sesuai ketukan
    //    animasi pantulan logo clay (pop -> bubble 1 -> bubble 2 -> chime)
    try {
      await Future<void>.delayed(const Duration(milliseconds: 50));
      if (!_soundEnabled) return;
      await SystemSound.play(SystemSoundType.click);
      await HapticFeedback.lightImpact();

      await Future<void>.delayed(const Duration(milliseconds: 220));
      if (!_soundEnabled) return;
      await SystemSound.play(SystemSoundType.click);

      await Future<void>.delayed(const Duration(milliseconds: 260));
      if (!_soundEnabled) return;
      await SystemSound.play(SystemSoundType.click);
      await HapticFeedback.selectionClick();
    } catch (_) {
      // Abaikan bila dijalankan di lingkungan headless widget test
    }
  }
}
