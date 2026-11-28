import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/core/theme/app_colors.dart';
import 'package:mamyukk/core/theme/app_text_styles.dart';
import 'package:mamyukk/core/theme/clay.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/core/utils/app_snackbar.dart';
import 'package:mamyukk/core/utils/formatters.dart';
import 'package:mamyukk/models/warung.dart';
import 'package:mamyukk/models/warung_order.dart';
import 'package:mamyukk/providers/auth_provider.dart';
import 'package:mamyukk/providers/order_provider.dart';
import 'package:mamyukk/widgets/clay_button.dart';
import 'package:mamyukk/widgets/clay_card.dart';
import 'package:mamyukk/widgets/clay_icon_button.dart';
import 'package:mamyukk/widgets/clay_text_field.dart';
import 'package:mamyukk/widgets/info_note.dart';
import 'package:mamyukk/widgets/screen_background.dart';
import 'package:mamyukk/widgets/warung_image.dart';
import 'package:provider/provider.dart';

/// Halaman pesan: pilih jumlah porsi + catatan, lalu simpan pesanan **lokal**.
///
/// Fase 2 belum punya backend: pesanan hanya draft yang tersimpan di
/// perangkat dan tidak dikirim ke warung.
class OrderScreen extends StatefulWidget {
  const OrderScreen({required this.warung, super.key});

  final Warung warung;

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  static const int _minPortion = 1;
  static const int _maxPortion = 10;

  final TextEditingController _note = TextEditingController();
  int _quantity = 1;
  bool _saving = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  int get _totalMin => widget.warung.priceMin * _quantity;
  int get _totalMax => widget.warung.priceMax * _quantity;

  void _changeQuantity(int delta) {
    final int next = (_quantity + delta).clamp(_minPortion, _maxPortion);
    if (next == _quantity) return;
    setState(() => _quantity = next);
  }

  Future<void> _save() async {
    if (_saving) return;
    final AuthProvider auth = context.read<AuthProvider>();
    if (!auth.isSignedIn) {
      showAppSnackBar(
        context,
        'Masuk atau daftar dulu untuk memesan ya.',
        type: AppSnackType.error,
      );
      return;
    }
    setState(() => _saving = true);
    final WarungOrder order = await context.read<OrderProvider>().create(
      warung: widget.warung,
      quantity: _quantity,
      note: _note.text,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => _OrderSavedDialog(order: order),
    );
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final Warung warung = widget.warung;
    final AuthProvider auth = context.watch<AuthProvider>();
    final String greeting = auth.isSignedIn
        ? 'Pesan sebagai ${auth.displayName}'
        : 'Masuk dulu untuk memesan';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: ScreenBackground(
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
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text('Pesan makanan', style: AppTextStyles.h3),
                          Text(greeting, style: AppTextStyles.caption),
                        ],
                      ),
                    ),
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
                    ClayCard(
                      radius: AppRadius.lg,
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Row(
                        children: <Widget>[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            child: SizedBox(
                              width: 64,
                              height: 64,
                              child: WarungImage(
                                warung: warung,
                                cacheWidth: 180,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  warung.name,
                                  style: AppTextStyles.bodyStrong,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  warung.address,
                                  style: AppTextStyles.caption,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  Formatters.priceRange(
                                    warung.priceMin,
                                    warung.priceMax,
                                  ),
                                  style: AppTextStyles.label.copyWith(
                                    color: AppColors.primaryDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Text('Jumlah porsi', style: AppTextStyles.h3),
                    const SizedBox(height: AppSpacing.sm),
                    ClayCard(
                      radius: AppRadius.md,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.md,
                      ),
                      child: Row(
                        children: <Widget>[
                          _QuantityButton(
                            icon: Icons.remove_rounded,
                            tooltip: 'Kurangi porsi',
                            onTap: _quantity > _minPortion
                                ? () => _changeQuantity(-1)
                                : null,
                          ),
                          Expanded(
                            child: Column(
                              children: <Widget>[
                                Text(
                                  '$_quantity',
                                  style: AppTextStyles.h2.copyWith(
                                    color: AppColors.brown,
                                  ),
                                ),
                                Text('porsi', style: AppTextStyles.caption),
                              ],
                            ),
                          ),
                          _QuantityButton(
                            icon: Icons.add_rounded,
                            tooltip: 'Tambah porsi',
                            onTap: _quantity < _maxPortion
                                ? () => _changeQuantity(1)
                                : null,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    ClayTextField(
                      label: 'Catatan (opsional)',
                      controller: _note,
                      hint: 'Contoh: tanpa sambal, nasi setengah',
                      prefixIcon: Icons.edit_note_rounded,
                      maxLines: 3,
                      minLines: 2,
                      textCapitalization: TextCapitalization.sentences,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    ClayCard(
                      radius: AppRadius.md,
                      color: AppColors.peachSoft,
                      depth: ClayDepth.soft,
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Row(
                        children: <Widget>[
                          const Icon(
                            Icons.payments_rounded,
                            size: 18,
                            color: AppColors.primaryDark,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              'Estimasi total',
                              style: AppTextStyles.bodyStrong,
                            ),
                          ),
                          Text(
                            Formatters.priceRange(_totalMin, _totalMax),
                            style: AppTextStyles.h3.copyWith(
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const InfoNote(
                      text:
                          'Pesanan hanya tersimpan di perangkat sebagai draft. '
                          'Belum dikirim ke warung atau server mana pun.',
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    if (!auth.isSignedIn) ...<Widget>[
                      InfoNote(
                        icon: Icons.lock_outline_rounded,
                        text:
                            'Fitur pesan khusus pengguna yang sudah masuk. '
                            'Kembali ke beranda lalu pilih "Masuk" atau '
                            '"Buat akun baru".',
                        background: AppColors.dangerSoft,
                        foreground: AppColors.danger,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      ClayButton(
                        label: 'Kembali ke beranda',
                        variant: ClayButtonVariant.secondary,
                        icon: Icons.arrow_back_rounded,
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                    ] else
                      ClayButton(
                        label: 'Simpan pesanan',
                        icon: Icons.shopping_bag_rounded,
                        isLoading: _saving,
                        onPressed: _saving ? null : _save,
                      ),
                    const SizedBox(height: AppSpacing.md),
                    Center(
                      child: Text(
                        'Harga memakai ${AppConstants.mockDataShort.toLowerCase()} '
                        'warung (belum diverifikasi).',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.micro.copyWith(
                          color: AppColors.muted,
                        ),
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

class _QuantityButton extends StatelessWidget {
  const _QuantityButton({
    required this.icon,
    required this.onTap,
    required this.tooltip,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    final bool enabled = onTap != null;
    return ClayIconButton(
      icon: icon,
      tooltip: tooltip,
      size: 42,
      background: enabled ? AppColors.white : AppColors.creamDeep,
      iconColor: enabled ? AppColors.brown : AppColors.muted,
      onTap: enabled ? onTap! : () {},
    );
  }
}

/// Dialog konfirmasi setelah pesanan tersimpan.
class _OrderSavedDialog extends StatelessWidget {
  const _OrderSavedDialog({required this.order});

  final WarungOrder order;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 56,
              height: 56,
              decoration: Clay.decoration(
                color: AppColors.mintSoft,
                radius: 28,
                depth: ClayDepth.soft,
              ),
              child: const Icon(
                Icons.check_rounded,
                color: AppColors.mintDeep,
                size: 30,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Pesanan tercatat',
              style: AppTextStyles.h3,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              '${order.quantityLabel} ${order.warungName} · '
              '${order.totalLabel}',
              style: AppTextStyles.caption,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Masih draft lokal (${order.status.label.toLowerCase()}). '
              'Belum dikirim ke warung.',
              style: AppTextStyles.micro.copyWith(color: AppColors.muted),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            ClayButton(
              label: 'Oke, mengerti',
              size: ClayButtonSize.medium,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
