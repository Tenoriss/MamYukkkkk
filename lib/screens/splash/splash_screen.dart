import 'dart:math' as math;

import 'package:mamyukk/core/config/app_config.dart';
import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/core/config/app_routes.dart';
import 'package:mamyukk/core/theme/app_colors.dart';
import 'package:mamyukk/core/theme/app_text_styles.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/providers/auth_provider.dart';
import 'package:mamyukk/services/storage_service.dart';
import 'package:mamyukk/widgets/illustration.dart';
import 'package:mamyukk/widgets/screen_background.dart';
import 'package:provider/provider.dart';

/// Splash: logo + ilustrasi clay + tagline, lalu lanjut sesuai status pengguna.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  final StorageService _storage = StorageService();
  late final AnimationController _controller;
  late final Animation<double> _logo;
  late final Animation<double> _text;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _logo = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, 0.75, curve: Curves.easeOutBack),
    );
    _text = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.35, 1, curve: Curves.easeOut),
    );
    _controller.forward();
    _bootstrap();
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
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ScreenBackground(
        gradientColors: const <Color>[Color(0xFFFFE4D2), AppColors.background],
        child: SafeArea(
          child: Column(
            children: <Widget>[
              const Spacer(flex: 3),
              ScaleTransition(
                scale: Tween<double>(begin: 0.82, end: 1).animate(_logo),
                child: FadeTransition(
                  opacity: _controller,
                  child: const ClayIllustration(
                    asset: AppAssets.mascot,
                    height: 208,
                  ),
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
                    children: <Widget>[
                      Text.rich(
                        TextSpan(
                          children: <InlineSpan>[
                            TextSpan(
                              text: 'Mamy',
                              style: AppTextStyles.display.copyWith(
                                fontSize: 42,
                                letterSpacing: -1.4,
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
                      ),
                      const SizedBox(height: 6),
                      Text(
                        AppConstants.tagline,
                        style: AppTextStyles.subtitle.copyWith(
                          color: AppColors.brownSoft,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(flex: 4),
              const _LoadingDots(),
              const SizedBox(height: AppSpacing.md),
              Text(
                '${AppConstants.phaseLabel} · v${AppConstants.appVersion}',
                style: AppTextStyles.micro.copyWith(color: AppColors.muted),
              ),
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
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
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Opacity(
                  opacity:
                      0.3 +
                      0.7 *
                          (0.5 +
                              0.5 *
                                  math.sin(
                                    (_controller.value + i * 0.22) *
                                        2 *
                                        math.pi,
                                  )),
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
