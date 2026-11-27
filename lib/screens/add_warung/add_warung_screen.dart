import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/core/theme/app_colors.dart';
import 'package:mamyukk/core/theme/app_text_styles.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/core/utils/app_snackbar.dart';
import 'package:mamyukk/core/utils/formatters.dart';
import 'package:mamyukk/core/utils/validators.dart';
import 'package:mamyukk/models/food_category.dart';
import 'package:mamyukk/models/warung.dart';
import 'package:mamyukk/providers/location_provider.dart';
import 'package:mamyukk/providers/warung_provider.dart';
import 'package:mamyukk/screens/add_warung/widgets/photo_picker.dart';
import 'package:mamyukk/widgets/category_chip.dart';
import 'package:mamyukk/widgets/clay_button.dart';
import 'package:mamyukk/widgets/clay_icon_button.dart';
import 'package:mamyukk/widgets/clay_text_field.dart';
import 'package:mamyukk/widgets/info_note.dart';
import 'package:mamyukk/widgets/screen_background.dart';
import 'package:provider/provider.dart';

/// Form tambah warung (validasi frontend + simpan ke state lokal).
class AddWarungScreen extends StatefulWidget {
  const AddWarungScreen({super.key});

  @override
  State<AddWarungScreen> createState() => _AddWarungScreenState();
}

class _AddWarungScreenState extends State<AddWarungScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _priceMinController = TextEditingController();
  final TextEditingController _priceMaxController = TextEditingController();
  final TextEditingController _latController = TextEditingController();
  final TextEditingController _lngController = TextEditingController();

  FoodCategory _category = FoodCategory.bakso;
  String _photo = AppAssets.samplePhotos.first;
  bool _submitting = false;
  String? _priceRangeError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final LocationProvider location = context.read<LocationProvider>();
      final double? lat = location.coordinate?.latitude;
      final double? lng = location.coordinate?.longitude;
      if (lat != null && lng != null) {
        _latController.text = lat.toStringAsFixed(6);
        _lngController.text = lng.toStringAsFixed(6);
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _descriptionController.dispose();
    _priceMinController.dispose();
    _priceMaxController.dispose();
    _latController.dispose();
    _lngController.dispose();
    super.dispose();
  }

  Future<void> _useCurrentLocation() async {
    final LocationProvider location = context.read<LocationProvider>();
    final bool ok = await location.requestLocation();
    if (!mounted) return;
    final coordinate = location.coordinate;
    if (ok && coordinate != null) {
      setState(() {
        _latController.text = coordinate.latitude.toStringAsFixed(6);
        _lngController.text = coordinate.longitude.toStringAsFixed(6);
      });
      showAppSnackBar(
        context,
        'Koordinat diisi dari lokasi saat ini.',
        type: AppSnackType.success,
      );
    } else {
      showAppSnackBar(
        context,
        location.message ?? 'Lokasi belum bisa dibaca.',
        type: AppSnackType.warning,
      );
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final bool formValid = _formKey.currentState?.validate() ?? false;
    final int min = Validators.toInt(_priceMinController.text) ?? 0;
    final int max = Validators.toInt(_priceMaxController.text) ?? 0;
    final String? rangeError = max > 0 && min > 0 && max < min
        ? 'Harga maksimal tidak boleh lebih kecil dari harga minimal.'
        : null;

    setState(() => _priceRangeError = rangeError);

    if (!formValid || rangeError != null) {
      showAppSnackBar(
        context,
        'Periksa kembali data warung kamu.',
        type: AppSnackType.warning,
      );
      return;
    }

    setState(() => _submitting = true);

    final Warung warung = Warung(
      id: 'draft-${DateTime.now().millisecondsSinceEpoch}',
      name: _nameController.text.trim(),
      address: _addressController.text.trim(),
      latitude: Validators.toDouble(_latController.text) ?? 0,
      longitude: Validators.toDouble(_lngController.text) ?? 0,
      categoryId: _category.id,
      priceMin: min,
      priceMax: max,
      description: _descriptionController.text.trim(),
      imageAsset: _photo,
      openTime: '08:00',
      closeTime: '21:00',
      rating: 0,
      reviewCount: 0,
      tags: const <String>['Draft lokal'],
      studentFriendly: min <= 12000,
      isLocalDraft: true,
    );

    await context.read<WarungProvider>().addWarung(warung);
    if (!mounted) return;
    setState(() => _submitting = false);

    showAppSnackBar(
      context,
      '${warung.name} ditambahkan (tersimpan lokal, belum ke server).',
      type: AppSnackType.success,
      duration: const Duration(seconds: 4),
    );
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: ScreenBackground(
        child: SafeArea(
          bottom: false,
          child: Form(
            key: _formKey,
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
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text('Tambah warung', style: AppTextStyles.h2),
                          Text(
                            'Bagikan warung langgananmu',
                            style: AppTextStyles.caption,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                const InfoNote(
                  icon: Icons.science_outlined,
                  text:
                      'Fase 2: data hanya disimpan di memori aplikasi (belum dikirim ke server). '
                      'Membuka ulang aplikasi akan menghapus draft ini.',
                ),
                const SizedBox(height: AppSpacing.xl),
                ClayTextField(
                  key: const Key('add-name'),
                  label: 'Nama warung',
                  controller: _nameController,
                  hint: 'Contoh: Bakso Pak Kumis',
                  prefixIcon: Icons.storefront_rounded,
                  validator: Validators.warungName,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: AppSpacing.lg),
                ClayTextField(
                  key: const Key('add-address'),
                  label: 'Alamat lengkap',
                  controller: _addressController,
                  hint: 'Jl. Overste Isdiman No. 12, Purwokerto',
                  prefixIcon: Icons.place_rounded,
                  maxLines: 2,
                  minLines: 1,
                  validator: Validators.address,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text('Kategori', style: AppTextStyles.label),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: <Widget>[
                    for (final FoodCategory category in FoodCategory.filters)
                      CategoryChip(
                        category: category,
                        compact: true,
                        selected: _category == category,
                        onTap: () => setState(() => _category = category),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                ClayTextField(
                  key: const Key('add-description'),
                  label: 'Deskripsi singkat',
                  controller: _descriptionController,
                  hint: 'Menu andalan, porsi, suasana tempat…',
                  maxLines: 4,
                  minLines: 3,
                  validator: Validators.description,
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: ClayTextField(
                        key: const Key('add-price-min'),
                        label: 'Harga min',
                        controller: _priceMinController,
                        hint: '10000',
                        prefixIcon: Icons.payments_rounded,
                        keyboardType: TextInputType.number,
                        validator: (String? value) =>
                            Validators.price(value, field: 'Harga min'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: ClayTextField(
                        key: const Key('add-price-max'),
                        label: 'Harga maks',
                        controller: _priceMaxController,
                        hint: '18000',
                        prefixIcon: Icons.payments_rounded,
                        keyboardType: TextInputType.number,
                        validator: (String? value) =>
                            Validators.price(value, field: 'Harga maks'),
                      ),
                    ),
                  ],
                ),
                if (_priceRangeError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6, left: 4),
                    child: Text(
                      _priceRangeError!,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.danger,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                const SizedBox(height: 6),
                Builder(
                  builder: (BuildContext context) {
                    final int min =
                        Validators.toInt(_priceMinController.text) ?? 0;
                    if (min <= 0) return const SizedBox.shrink();
                    return Text(
                      'Kisaran: ${Formatters.priceRange(min, Validators.toInt(_priceMaxController.text) ?? 0)}',
                      style: AppTextStyles.caption,
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                Text('Titik lokasi', style: AppTextStyles.label),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: ClayTextField(
                        key: const Key('add-latitude'),
                        label: 'Latitude',
                        controller: _latController,
                        hint: '-7.424900',
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                        validator: Validators.latitude,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: ClayTextField(
                        key: const Key('add-longitude'),
                        label: 'Longitude',
                        controller: _lngController,
                        hint: '109.239600',
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                        validator: Validators.longitude,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                ClayButton(
                  label: 'Ambil dari lokasi saya',
                  icon: Icons.my_location_rounded,
                  variant: ClayButtonVariant.secondary,
                  size: ClayButtonSize.small,
                  expand: false,
                  onPressed: _useCurrentLocation,
                ),
                const SizedBox(height: AppSpacing.xl),
                Text('Foto warung', style: AppTextStyles.label),
                const SizedBox(height: AppSpacing.sm),
                PhotoPicker(
                  selected: _photo,
                  onSelected: (String asset) => setState(() => _photo = asset),
                ),
                const SizedBox(height: AppSpacing.xl),
                ClayButton(
                  label: 'Simpan warung',
                  icon: Icons.save_rounded,
                  isLoading: _submitting,
                  onPressed: _submitting ? null : _submit,
                ),
                const SizedBox(height: AppSpacing.sm),
                ClayButton(
                  label: 'Batal',
                  variant: ClayButtonVariant.ghost,
                  size: ClayButtonSize.medium,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
