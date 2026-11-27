import 'package:mamyukk/core/config/app_routes.dart';
import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/core/theme/app_colors.dart';
import 'package:mamyukk/core/theme/app_text_styles.dart';
import 'package:mamyukk/core/theme/clay.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/screens/onboarding/widgets/onboarding_slide.dart';
import 'package:mamyukk/services/storage_service.dart';
import 'package:mamyukk/widgets/clay_button.dart';
import 'package:mamyukk/widgets/illustration.dart';
import 'package:mamyukk/widgets/screen_background.dart';

/// Onboarding 3 halaman: terdekat → budget → jelajah.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  final StorageService _storage = StorageService();
  int _index = 0;

  bool get _isLast => _index == onboardingSlides.length - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await _storage.setOnboardingCompleted(true);
    if (!mounted) return;
    await Navigator.of(context).pushReplacementNamed(AppRoutes.location);
  }

  void _next() {
    if (_isLast) {
      _finish();
      return;
    }
    _controller.nextPage(
      duration: AppDurations.slow,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final OnboardingSlide slide = onboardingSlides[_index];
    return Scaffold(
      body: ScreenBackground(
        gradientColors: <Color>[AppColors.background, AppColors.peachSoft],
        child: SafeArea(
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenX,
                  AppSpacing.md,
                  AppSpacing.md,
                  0,
                ),
                child: Row(
                  children: <Widget>[
                    const ClayIllustration(asset: AppAssets.mascot, height: 34),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      AppConstants.appName,
                      style: AppTextStyles.h3.copyWith(letterSpacing: -0.6),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: _finish,
                      style: TextButton.styleFrom(
                        minimumSize: const Size(0, 36),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'Lewati',
                        style: AppTextStyles.label.copyWith(
                          color: AppColors.muted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: onboardingSlides.length,
                  onPageChanged: (int index) => setState(() => _index = index),
                  itemBuilder: (BuildContext context, int index) {
                    return _SlideView(slide: onboardingSlides[index]);
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenX,
                  AppSpacing.sm,
                  AppSpacing.screenX,
                  AppSpacing.xxl,
                ),
                child: Column(
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        for (int i = 0; i < onboardingSlides.length; i++)
                          _Dot(active: i == _index),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    ClayButton(
                      label: _isLast ? 'Mulai, Mamyukk!' : 'Lanjut',
                      icon: _isLast
                          ? Icons.restaurant_menu_rounded
                          : Icons.arrow_forward_rounded,
                      onPressed: _next,
                    ),
                    const SizedBox(height: AppSpacing.sm + 2),
                    Text(
                      '${slide.badge} · halaman ${_index + 1} dari ${onboardingSlides.length}',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SlideView extends StatelessWidget {
  const _SlideView({required this.slide});

  final OnboardingSlide slide;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenX),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Color.alphaBlend(
                slide.accent.withValues(alpha: 0.12),
                AppColors.white,
              ),
            ),
            child: ClayIllustration(asset: slide.asset, height: 208),
          ),
          const SizedBox(height: AppSpacing.xxl),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Color.alphaBlend(
                slide.accent.withValues(alpha: 0.14),
                AppColors.white,
              ),
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Text(
              slide.badge.toUpperCase(),
              style: AppTextStyles.micro.copyWith(color: slide.accent),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            slide.title,
            textAlign: TextAlign.center,
            style: AppTextStyles.h1,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            slide.description,
            textAlign: TextAlign.center,
            style: AppTextStyles.body.copyWith(color: AppColors.brownSoft),
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: AppDurations.fast,
      margin: const EdgeInsets.symmetric(horizontal: 3),
      width: active ? 26 : 8,
      height: 8,
      decoration: Clay.decoration(
        color: active ? AppColors.primary : AppColors.peach,
        radius: 999,
        depth: ClayDepth.flat,
      ),
    );
  }
}
