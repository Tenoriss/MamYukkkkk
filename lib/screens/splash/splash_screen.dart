import 'dart:math' as math;

import 'package:mamyukk/core/config/app_config.dart';
import 'package:mamyukk/core/config/app_routes.dart';
import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/core/theme/app_colors.dart';
import 'package:mamyukk/core/theme/app_text_styles.dart';
import 'package:mamyukk/core/theme/clay.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/providers/auth_provider.dart';
import 'package:mamyukk/services/sound_service.dart';
import 'package:mamyukk/services/storage_service.dart';
import 'package:mamyukk/widgets/illustration.dart';
import 'package:mamyukk/widgets/screen_background.dart';
import 'package:provider/provider.dart';

/// Splash: logo + ilustrasi clay beranimasi + tagline, lalu lanjut sesuai status pengguna.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  final StorageService _storage = StorageService();
  late final AnimationController _controller;
  late final AnimationController _floatController;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _logoTiltIntro;
  late final Animation<double> _text;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
    _logoScale = Tween<double>(begin: 0.58, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0, 0.78, curve: Curves.easeOutBack),
      ),
    );
    _logoOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, 0.55, curve: Curves.easeOut),
    );
    _logoTiltIntro = Tween<double>(begin: -0.09, end: 0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0, 0.78, curve: Curves.easeOutBack),
      ),
    );
    _text = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.35, 1, curve: Curves.easeOut),
    );
    _controller.forward();
    SplashSoundService.instance.playSplashLogoChime();
    _bootstrap();
  }

  void _replayLogoAnimationAndSound() {
    _controller.forward(from: 0);
    SplashSoundService.instance.playSplashLogoChime();
  }

  Future<void> _bootstrap() async {
    final AuthProvider auth = context.read<AuthProvider>();
    final List<Object?> results = await Future.wait<Object?>(<Future<Object?>>[
      _storage.isOnboardingCompleted(),
      Future<Object?>.delayed(AppDurations.splash),
      auth.ensureReady(),
    ]);
    final bool onboardingDone = results.first as bool? ?? false;
    // Sudah punya sesi (masuk atau tamu) → langsung ke aplikasi.
    // Belum pernah masuk → landing page (Masuk / Buat akun / Tamu).
    final bool hasSession =
        auth.isSignedIn || (AppConfig.allowGuestBrowsing && auth.isGuest);
    final String next = hasSession
        ? (onboardingDone ? AppRoutes.shell : AppRoutes.onboarding)
        : AppRoutes.landing;
    if (!mounted) return;
    await Navigator.of(context).pushReplacementNamed(next);
  }

  @override
  void dispose() {
    _floatController.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.nightBackground : AppColors.background,
      body: ScreenBackground(
        gradientColors: isDark
            ? AppColors.nightGradient
            : const <Color>[Color(0xFFFFE4D2), AppColors.background],
        child: SafeArea(
          child: SizedBox(
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                const Spacer(flex: 1),
                GestureDetector(
                  onTap: _replayLogoAnimationAndSound,
                  behavior: HitTestBehavior.opaque,
                  child: _AnimatedSplashLogo(
                    introScale: _logoScale,
                    introOpacity: _logoOpacity,
                    introTilt: _logoTiltIntro,
                    floatAnimation: _floatController,
                    isDark: isDark,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                FadeTransition(
                  opacity: _text,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.18),
                      end: Offset.zero,
                    ).animate(_text),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        Text.rich(
                          TextSpan(
                            children: <InlineSpan>[
                              TextSpan(
                                text: 'Mamy',
                                style: AppTextStyles.display.copyWith(
                                  fontSize: 42,
                                  letterSpacing: -1.4,
                                  color: isDark
                                      ? AppColors.nightText
                                      : AppColors.brown,
                                ),
                              ),
                              TextSpan(
                                text: 'ukk',
                                style: AppTextStyles.display.copyWith(
                                  fontSize: 42,
                                  letterSpacing: -1.4,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          AppConstants.tagline,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.subtitle.copyWith(
                            color: isDark
                                ? AppColors.nightSubtext
                                : AppColors.brownSoft,
                          ),
                        ),
                        if (isDark) ...<Widget>[
                          const SizedBox(height: AppSpacing.md),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: Clay.decoration(
                              color: AppColors.nightElevated,
                              radius: AppRadius.pill,
                              depth: ClayDepth.soft,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                const Icon(
                                  Icons.nightlight_round,
                                  size: 13,
                                  color: AppColors.butter,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Mode Begadang · 21.00–04.00',
                                  style: AppTextStyles.micro.copyWith(
                                    color: AppColors.butter,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const Spacer(flex: 1),
                const _LoadingDots(),
                const SizedBox(height: AppSpacing.md),
                Text(
                  '${AppConstants.phaseLabel} · v${AppConstants.appVersion}',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.micro.copyWith(
                    color: isDark ? AppColors.nightSubtext : AppColors.muted,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AnimatedSplashLogo extends StatelessWidget {
  const _AnimatedSplashLogo({
    required this.introScale,
    required this.introOpacity,
    required this.introTilt,
    required this.floatAnimation,
    this.isDark = false,
  });

  final Animation<double> introScale;
  final Animation<double> introOpacity;
  final Animation<double> introTilt;
  final Animation<double> floatAnimation;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge(<Listenable>[
        introScale,
        introOpacity,
        introTilt,
        floatAnimation,
      ]),
      builder: (BuildContext context, Widget? child) {
        final double phase = floatAnimation.value * 2 * math.pi;
        final double bobY = math.sin(phase) * 7.5;
        final double tilt = introTilt.value + math.sin(phase) * 0.032;
        final double breath = 1.0 + math.cos(phase) * 0.024;
        final double haloScale = 0.96 + (0.5 + 0.5 * math.sin(phase)) * 0.08;
        final double shadowScale = 0.92 - math.sin(phase) * 0.10;

        return Opacity(
          opacity: introOpacity.value.clamp(0.0, 1.0),
          child: Transform.scale(
            scale: introScale.value * breath,
            child: SizedBox(
              width: 244,
              height: 232,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  // Halo lingkaran clay lembut di belakang maskot
                  Transform.scale(
                    scale: haloScale,
                    child: Container(
                      width: 188,
                      height: 188,
                      decoration: Clay.decoration(
                        color: isDark
                            ? AppColors.nightCard
                            : AppColors.peachSoft,
                        radius: AppRadius.pill,
                        depth: ClayDepth.soft,
                      ),
                    ),
                  ),
                  // Ornamen gelembung clay mengambang di sekitar logo
                  Positioned(
                    top: 18 + math.cos(phase) * 5,
                    left: 20,
                    child: _ClayBubble(
                      size: 16,
                      color: AppColors.butter,
                    ),
                  ),
                  Positioned(
                    top: 28 - math.sin(phase) * 5,
                    right: 18,
                    child: _ClayBubble(
                      size: 13,
                      color: AppColors.mint,
                    ),
                  ),
                  Positioned(
                    bottom: 36 + math.sin(phase + 1.2) * 4,
                    left: 26,
                    child: _ClayBubble(
                      size: 11,
                      color: AppColors.peach,
                    ),
                  ),
                  // Bayangan alas clay dinamis yang mengecil saat maskot melayang naik
                  Positioned(
                    bottom: 8,
                    child: Transform.scale(
                      scaleX: shadowScale,
                      scaleY: 0.75,
                      child: Container(
                        width: 116,
                        height: 18,
                        decoration: BoxDecoration(
                          color: AppColors.clayShadowSoft,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                      ),
                    ),
                  ),
                  // Maskot utama Mamyukk dengan efek melayang & goyang halus.
                  // Offset X +28px mengompensasi bayangan lantai kanan pada
                  // aset mascot_logo.png agar mangkuk & wajah maskot tepat
                  // berada di titik tengah vertikal/horizontal di atas judul.
                  Transform.translate(
                    offset: Offset(28, bobY - 4),
                    child: Transform.rotate(
                      angle: tilt,
                      child: child,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
      child: const ClayIllustration(
        asset: AppAssets.mascot,
        height: 208,
      ),
    );
  }
}

class _ClayBubble extends StatelessWidget {
  const _ClayBubble({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: Clay.decoration(
        color: color,
        radius: AppRadius.pill,
        depth: ClayDepth.soft,
      ),
    );
  }
}

class _LoadingDots extends StatefulWidget {
  const _LoadingDots();

  @override
  State<_LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<_LoadingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            for (int i = 0; i < 3; i++)
              Builder(
                builder: (BuildContext context) {
                  final double wave =
                      0.5 +
                      0.5 *
                          math.sin(
                            (_controller.value + i * 0.22) * 2 * math.pi,
                          );
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Transform.translate(
                      offset: Offset(0, -3.5 * wave),
                      child: Opacity(
                        opacity: 0.35 + 0.65 * wave,
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: Clay.decoration(
                            color: AppColors.primary,
                            radius: AppRadius.pill,
                            depth: ClayDepth.soft,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
          ],
        );
      },
    );
  }
}
