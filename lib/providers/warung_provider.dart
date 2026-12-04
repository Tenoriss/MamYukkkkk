import 'dart:async';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/data/repositories/warung_repository.dart';
import 'package:mamyukk/models/coordinate.dart';
import 'package:mamyukk/models/food_category.dart';
import 'package:mamyukk/models/price_range.dart';
import 'package:mamyukk/models/sort_option.dart';
import 'package:mamyukk/models/warung.dart';

/// Status pemuatan data warung.
enum WarungLoadStatus { idle, loading, ready, error }

/// Sumber kebenaran tunggal untuk daftar warung, filter, pencarian, dan urutan.
///
/// Semua daftar turunan di-cache dan hanya dihitung ulang saat filter berubah,
/// sehingga widget tidak melakukan perhitungan berat di `build`.
class WarungProvider extends ChangeNotifier {
  WarungProvider({WarungRepository? repository})
    : _repository = repository ?? MockWarungRepository();

  final WarungRepository _repository;

  WarungLoadStatus _status = WarungLoadStatus.idle;
  String? _errorMessage;
  List<Warung> _all = const <Warung>[];
  Coordinate? _origin;

  String _query = '';
  FoodCategory _category = FoodCategory.all;
  PriceRange _priceRange = PriceRange.all;
  SortOption _sort = SortOption.nearest;
  double? _radiusKm;

  /// Warung yang sedang dipilih di tab Peta (dipakai lintas halaman:
  /// tombol "Lihat di peta" pada detail warung).
  String? _mapFocusId;

  List<Warung>? _resultsCache;
  List<Warung>? _recommendedCache;
  List<Warung>? _nearestCache;

  // --- Getter state ---
  WarungLoadStatus get status => _status;
  bool get isLoading => _status == WarungLoadStatus.loading;
  bool get isReady => _status == WarungLoadStatus.ready;
  String? get errorMessage => _errorMessage;
  List<Warung> get all => _all;
  Coordinate? get origin => _origin;

  String get query => _query;
  FoodCategory get category => _category;
  PriceRange get priceRange => _priceRange;
  SortOption get sort => _sort;
  double? get radiusKm => _radiusKm;
  String? get mapFocusId => _mapFocusId;

  bool get hasActiveFilter =>
      _query.trim().isNotEmpty ||
      _category != FoodCategory.all ||
      _priceRange != PriceRange.all ||
      _radiusKm != null;

  int get activeFilterCount {
    int count = 0;
    if (_query.trim().isNotEmpty) count++;
    if (_category != FoodCategory.all) count++;
    if (_priceRange != PriceRange.all) count++;
    if (_radiusKm != null) count++;
    return count;
  }

  /// Daftar terfilter + terurut (dipakai Explore & Map).
  List<Warung> get results => _resultsCache ??= _computeResults();

  int get resultCount => results.length;

  /// Warung terdekat (tanpa filter) untuk section "di sekitarmu".
  List<Warung> get nearest =>
      _nearestCache ??= _sortedByDistance(List<Warung>.of(_all));

  /// Rekomendasi: rating tinggi lalu jarak terdekat.
  List<Warung> get recommended => _recommendedCache ??= _computeRecommended();

  List<Warung> nearby({int limit = 4}) =>
      nearest.take(limit).toList(growable: false);

  List<Warung> recommendedTop({int limit = 6}) =>
      recommended.take(limit).toList(growable: false);

  /// Warung yang masuk budget [maxPrice] (harga termurah <= budget).
  List<Warung> forBudget(
    int maxPrice, {
    FoodCategory? category,
    int limit = 12,
  }) {
    final FoodCategory selected = category ?? FoodCategory.all;
    final List<Warung> filtered = _all
        .where(
          (Warung warung) =>
              warung.priceMin <= maxPrice &&
              (selected == FoodCategory.all || warung.category == selected),
        )
        .toList();
    filtered.sort((Warung a, Warung b) {
      if (a.priceMin != b.priceMin) return a.priceMin.compareTo(b.priceMin);
      return b.rating.compareTo(a.rating);
    });
    return filtered.take(limit).toList(growable: false);
  }

  /// Warung yang buka pada jam begadang (21:00 – 04:00 pagi).
  List<Warung> forBegadang({
    FoodCategory? category,
    bool lateNightOnly = false,
    int limit = 20,
  }) {
    final FoodCategory selected = category ?? FoodCategory.all;
    final List<Warung> filtered = _all.where((Warung warung) {
      final bool matchesWindow = lateNightOnly
          ? warung.isOpenLateNight
          : warung.isOpenForBegadang;
      final bool matchesCategory =
          selected == FoodCategory.all || warung.category == selected;
      return matchesWindow && matchesCategory;
    }).toList();
    filtered.sort((Warung a, Warung b) {
      if (a.isOpenLateNight != b.isOpenLateNight) {
        return a.isOpenLateNight ? -1 : 1;
      }
      return b.rating.compareTo(a.rating);
    });
    return filtered.take(limit).toList(growable: false);
  }

  Warung? byId(String id) {
    for (final Warung warung in _all) {
      if (warung.id == id) return warung;
    }
    return null;
  }

  List<Warung> byIds(Iterable<String> ids) {
    final List<Warung> found = <Warung>[];
    for (final String id in ids) {
      final Warung? warung = byId(id);
      if (warung != null) found.add(warung);
    }
    return found;
  }

  // --- Fokus peta ---

  /// Memilih warung di tab Peta (mis. dari tombol "Lihat di peta").
  void focusOnMap(String? warungId) {
    if (_mapFocusId == warungId) return;
    _mapFocusId = warungId;
    notifyListeners();
  }

  void clearMapFocus() => focusOnMap(null);

  // --- Mutasi state ---
  Future<void> load() async {
    _status = WarungLoadStatus.loading;
    _errorMessage = null;
    notifyListeners();
    try {
      final List<Warung> items = await _repository.fetchWarungs();
      _all = _withDistances(items);
      _status = WarungLoadStatus.ready;
      _invalidateCaches();
    } catch (error) {
      _errorMessage = 'Gagal memuat data warung: $error';
      _status = WarungLoadStatus.error;
      notifyListeners();
    }
  }

  /// Dipanggil setiap koordinat pengguna berubah.
  void setOrigin(Coordinate? coordinate) {
    if (coordinate == _origin) return;
    _origin = coordinate;
    _all = _withDistances(_all);
    _invalidateCaches();
  }

  void setQuery(String value) {
    if (_query == value) return;
    _query = value;
    _invalidateFilters();
  }

  void setCategory(FoodCategory value) {
    if (_category == value) return;
    _category = value;
    _invalidateFilters();
  }

  /// Tap chip kategori: tap kategori aktif = kembali ke "Semua".
  void toggleCategory(FoodCategory value) {
    setCategory(_category == value ? FoodCategory.all : value);
  }

  void setPriceRange(PriceRange value) {
    if (_priceRange == value) return;
    _priceRange = value;
    _invalidateFilters();
  }

  void setSort(SortOption value) {
    if (_sort == value) return;
    _sort = value;
    _invalidateFilters();
  }

  void setRadius(double? value) {
    if (_radiusKm == value) return;
    _radiusKm = value;
    _invalidateFilters();
  }

  void resetFilters({bool keepQuery = false}) {
    _category = FoodCategory.all;
    _priceRange = PriceRange.all;
    _radiusKm = null;
    _sort = SortOption.nearest;
    if (!keepQuery) _query = '';
    _invalidateFilters();
  }

  /// Menambahkan warung baru (Fase 1: hanya state lokal + repository mock).
  Future<Warung> addWarung(Warung warung) async {
    final Warung saved = await _repository.addWarung(warung);
    _all = <Warung>[saved, ..._all];
    _all = _withDistances(_all);
    _invalidateCaches();
    return saved;
  }

  // --- Internal ---
  /// Semua cache dibuang (dipakai saat data/lokasi berubah).
  void _invalidateCaches() {
    _resultsCache = null;
    _recommendedCache = null;
    _nearestCache = null;
    notifyListeners();
  }

  /// Hanya hasil filter yang dibuang.
  ///
  /// `nearest` & `recommended` sengaja dipertahankan karena tidak bergantung
  /// pada filter — sehingga mengetik di kolom pencarian tidak memicu
  /// perhitungan ulang section Home.
  void _invalidateFilters() {
    _resultsCache = null;
    notifyListeners();
  }

  List<Warung> _withDistances(List<Warung> items) {
    final Coordinate? origin = _origin;
    if (origin == null) return items;
    return items
        .map(
          (Warung warung) =>
              warung.withDistance(origin.distanceToKm(warung.coordinate)),
        )
        .toList(growable: false);
  }

  List<Warung> _sortedByDistance(List<Warung> items) {
    items.sort((Warung a, Warung b) {
      final double? da = a.distanceKm;
      final double? db = b.distanceKm;
      if (da == null && db == null) return a.name.compareTo(b.name);
      if (da == null) return 1;
      if (db == null) return -1;
      return da.compareTo(db);
    });
    return items;
  }

  List<Warung> _computeResults() {
    final String query = _query.trim().toLowerCase();
    final List<Warung> filtered = _all.where((Warung warung) {
      if (_category != FoodCategory.all && warung.categoryId != _category.id) {
        return false;
      }
      if (!_priceRange.matches(warung.priceMin)) return false;
      if (_radiusKm != null &&
          warung.distanceKm != null &&
          warung.distanceKm! > _radiusKm!) {
        return false;
      }
      if (query.isEmpty) return true;
      final String haystack = <String>[
        warung.name,
        warung.address,
        warung.categoryLabel,
        warung.description,
        ...warung.tags,
      ].join(' ').toLowerCase();
      return haystack.contains(query);
    }).toList();

    switch (_sort) {
      case SortOption.nearest:
        return _sortedByDistance(filtered);
      case SortOption.cheapest:
        filtered.sort((Warung a, Warung b) {
          if (a.priceMin != b.priceMin) return a.priceMin.compareTo(b.priceMin);
          return a.name.compareTo(b.name);
        });
        return filtered;
      case SortOption.topRated:
        filtered.sort((Warung a, Warung b) {
          final int byRating = b.rating.compareTo(a.rating);
          if (byRating != 0) return byRating;
          final double? da = a.distanceKm;
          final double? db = b.distanceKm;
          if (da == null || db == null) return 0;
          return da.compareTo(db);
        });
        return filtered;
    }
  }

  List<Warung> _computeRecommended() {
    final List<Warung> sorted = List<Warung>.of(_all)
      ..sort((Warung a, Warung b) {
        final int byRating = b.rating.compareTo(a.rating);
        if (byRating != 0) return byRating;
        return b.reviewCount.compareTo(a.reviewCount);
      });
    return sorted;
  }
}
