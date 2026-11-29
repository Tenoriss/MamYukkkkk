import 'package:mamyukk/core/config/app_routes.dart';
import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/core/theme/app_colors.dart';
import 'package:mamyukk/core/theme/app_text_styles.dart';
import 'package:mamyukk/core/theme/clay.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/core/utils/validators.dart';
import 'package:mamyukk/providers/auth_provider.dart';
import 'package:mamyukk/widgets/clay_button.dart';
import 'package:mamyukk/widgets/clay_card.dart';
import 'package:mamyukk/widgets/clay_icon_button.dart';
import 'package:mamyukk/widgets/clay_text_field.dart';
import 'package:mamyukk/widgets/illustration.dart';
import 'package:mamyukk/widgets/screen_background.dart';
import 'package:provider/provider.dart';

/// Halaman masuk (login lokal, tanpa server).
///
/// Bila berhasil, halaman ini `pop(true)` supaya pemanggil (landing, detail
/// warung, atau profil) bisa melanjutkan alurnya sendiri.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    // Bersihkan error lama agar tidak "nyangkut" dari sesi sebelumnya.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AuthProvider>().clearError();
    });
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    final AuthProvider auth = context.read<AuthProvider>();
    final bool ok = await auth.signIn(
      email: _email.text,
      password: _password.text,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    }
  }

  Future<void> _openSignUp() async {
    final bool? created = await Navigator.of(
      context,
    ).pushNamed<bool>(AppRoutes.signUp);
    if (!mounted) return;
    if (created == true) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final AuthProvider auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: ScreenBackground(
        gradientColors: const <Color>[Color(0xFFFFE7D8), AppColors.background],
        child: SafeArea(
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  0,
                ),
                child: Row(
                  children: <Widget>[
                    ClayIconButton(
                      icon: Icons.arrow_back_rounded,
                      tooltip: 'Kembali',
                      onTap: () => Navigator.of(context).maybePop(),
                    ),
                    const Spacer(),
                    Text(
                      'Masuk',
                      style: AppTextStyles.label.copyWith(
                        color: AppColors.brownSoft,
                      ),
                    ),
                    const Spacer(),
                    const SizedBox(width: 44),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xxl,
                    AppSpacing.lg,
                    AppSpacing.xxl,
                    AppSpacing.xxl,
                  ),
                  children: <Widget>[
                    Center(
                      child: Transform.translate(
                        offset: const Offset(15, 0),
                        child: const ClayIllustration(
                          asset: AppAssets.mascot,
                          height: 118,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Selamat datang kembali',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.h2.copyWith(
                        color: AppColors.brown,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Masuk untuk memesan makanan dari warung sekitar.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.brownSoft,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Form(
                      key: _formKey,
                      child: Column(
                        children: <Widget>[
                          ClayTextField(
                            label: 'Email',
                            controller: _email,
                            hint: 'nama@email.com',
                            prefixIcon: Icons.alternate_email_rounded,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            textCapitalization: TextCapitalization.none,
                            validator: Validators.email,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          ClayTextField(
                            label: 'Password',
                            controller: _password,
                            hint: 'Minimal 8 karakter',
                            prefixIcon: Icons.lock_outline_rounded,
                            textInputAction: TextInputAction.done,
                            textCapitalization: TextCapitalization.none,
                            validator: Validators.password,
                            suffix: _EyeToggle(
                              obscured: _obscure,
                              onTap: () => setState(() => _obscure = !_obscure),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (auth.errorMessage != null) ...<Widget>[
                      const SizedBox(height: AppSpacing.md),
                      _AuthErrorBanner(message: auth.errorMessage!),
                    ],
                    const SizedBox(height: AppSpacing.xl),
                    ClayButton(
                      label: 'Masuk',
                      icon: Icons.login_rounded,
                      isLoading: auth.isLoading,
                      onPressed: auth.isLoading ? null : _submit,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          'Belum punya akun?',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.brownSoft,
                          ),
                        ),
                        TextButton(
                          onPressed: auth.isLoading ? null : _openSignUp,
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.primaryDark,
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                            ),
                            minimumSize: const Size(0, 40),
                          ),
                          child: Text(
                            'Daftar di sini',
                            style: AppTextStyles.bodyStrong.copyWith(
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ClayCard(
                      radius: AppRadius.md,
                      depth: ClayDepth.soft,
                      color: AppColors.butterSoft,
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Icon(
                            Icons.lock_person_rounded,
                            size: 16,
                            color: AppColors.brownSoft,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              'Akun masih tersimpan di perangkat ini (belum ada '
                              'server). Jangan pakai password penting ya.',
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.brownSoft,
                                height: 1.45,
                              ),
                            ),
                          ),
                        ],
                      ),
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

/// Banner error clay (merah lembut) untuk kegagalan login/daftar.
class _AuthErrorBanner extends StatelessWidget {
  const _AuthErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: Clay.decoration(
        color: AppColors.dangerSoft,
        radius: AppRadius.md,
        depth: ClayDepth.soft,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Icon(
            Icons.error_outline_rounded,
            size: 17,
            color: AppColors.danger,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.danger,
                height: 1.45,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tombol mata untuk menampilkan/menyembunyikan password.
class _EyeToggle extends StatelessWidget {
  const _EyeToggle({required this.obscured, required this.onTap});

  final bool obscured;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: obscured ? 'Tampilkan password' : 'Sembunyikan password',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.only(left: AppSpacing.sm),
          child: Icon(
            obscured ? Icons.visibility_off_rounded : Icons.visibility_rounded,
            size: 18,
            color: AppColors.muted,
          ),
        ),
      ),
    );
  }
}
