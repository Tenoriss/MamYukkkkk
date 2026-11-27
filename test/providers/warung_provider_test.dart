import 'package:flutter_test/flutter_test.dart';
import 'package:mamyukk/data/mock_data/mock_warungs.dart';
import 'package:mamyukk/data/repositories/warung_repository.dart';
import 'package:mamyukk/models/coordinate.dart';
import 'package:mamyukk/models/food_category.dart';
import 'package:mamyukk/models/price_range.dart';
import 'package:mamyukk/models/sort_option.dart';
import 'package:mamyukk/models/warung.dart';
import 'package:mamyukk/providers/warung_provider.dart';

void main() {
  late WarungProvider provider;

  setUp(() {
    provider = WarungProvider(
      repository: MockWarungRepository(
        latency: Duration.zero,
        seed: List<Warung>.of(MockWarungs.all),
      ),
    );
  });

  test('load mengisi daftar dan status ready', () async {
    expect(provider.status, WarungLoadStatus.idle);
    await provider.load();
    expect(provider.status, WarungLoadStatus.ready);
    expect(provider.all.length, MockWarungs.all.length);
    expect(provider.isLoading, isFalse);
  });

  test('setOrigin menghitung jarak & mengurutkan terdekat', () async {
    await provider.load();
    provider.setOrigin(
      const Coordinate(latitude: -7.4249, longitude: 109.2396),
    );

    final List<Warung> results = provider.results;
    expect(results.every((Warung w) => w.hasDistance), isTrue);
    for (int i = 1; i < results.length; i++) {
      expect(
        results[i].distanceKm!,
        greaterThanOrEqualTo(results[i - 1].distanceKm!),
      );
    }
    expect(provider.nearby(limit: 3).length, 3);
  });

  test('pencarian lokal mencocokkan nama, alamat, dan tag', () async {
    await provider.load();
    provider.setQuery('bakso');
    expect(provider.results, isNotEmpty);
    expect(
      provider.results.every(
        (Warung w) =>
            w.name.toLowerCase().contains('bakso') ||
            w.description.toLowerCase().contains('bakso') ||
            w.tags.join(' ').toLowerCase().contains('bakso') ||
            w.categoryLabel.toLowerCase().contains('bakso') ||
            w.address.toLowerCase().contains('bakso'),
      ),
      isTrue,
    );

    provider.setQuery('tidak-ada-warung-ini');
    expect(provider.results, isEmpty);
  });

  test('filter kategori dan harga digabung', () async {
    await provider.load();
    provider.setCategory(FoodCategory.bakso);
    expect(
      provider.results.every((Warung w) => w.categoryId == 'bakso'),
      isTrue,
    );

    provider.setPriceRange(PriceRange.under10k);
    expect(provider.results.every((Warung w) => w.priceMin < 10000), isTrue);
    expect(provider.hasActiveFilter, isTrue);
  });

  test('sorting termurah dan rating tertinggi', () async {
    await provider.load();
    provider.setSort(SortOption.cheapest);
    final List<Warung> cheapest = provider.results;
    for (int i = 1; i < cheapest.length; i++) {
      expect(
        cheapest[i].priceMin,
        greaterThanOrEqualTo(cheapest[i - 1].priceMin),
      );
    }

    provider.setSort(SortOption.topRated);
    final List<Warung> rated = provider.results;
    for (int i = 1; i < rated.length; i++) {
      expect(rated[i].rating, lessThanOrEqualTo(rated[i - 1].rating));
    }
  });

  test('filter radius membuang warung yang jauh', () async {
    await provider.load();
    provider.setOrigin(
      const Coordinate(latitude: -7.4249, longitude: 109.2396),
    );
    provider.setRadius(1);
    expect(provider.results.every((Warung w) => w.distanceKm! <= 1), isTrue);
  });

  test('resetFilters mengembalikan state awal', () async {
    await provider.load();
    provider
      ..setQuery('sate')
      ..setCategory(FoodCategory.sate)
      ..setPriceRange(PriceRange.above20k)
      ..setRadius(3)
      ..setSort(SortOption.cheapest);

    provider.resetFilters();
    expect(provider.query, isEmpty);
    expect(provider.category, FoodCategory.all);
    expect(provider.priceRange, PriceRange.all);
    expect(provider.radiusKm, isNull);
    expect(provider.sort, SortOption.nearest);
    expect(provider.hasActiveFilter, isFalse);
    expect(provider.results.length, provider.all.length);
  });

  test('forBudget hanya mengembalikan warung di bawah budget', () async {
    await provider.load();
    final List<Warung> budget = provider.forBudget(10000);
    expect(budget, isNotEmpty);
    expect(budget.every((Warung w) => w.priceMin <= 10000), isTrue);
  });

  test('addWarung menambah ke awal daftar', () async {
    await provider.load();
    final int before = provider.all.length;
    await provider.addWarung(
      const Warung(
        id: 'draft-1',
        name: 'Warung Baru',
        address: 'Jl. Test No. 1, Purwokerto',
        latitude: -7.42,
        longitude: 109.24,
        categoryId: 'bakso',
        priceMin: 8000,
        priceMax: 12000,
        description: 'Deskripsi warung baru untuk pengujian aplikasi.',
        imageAsset: 'assets/images/food_bakso.jpg',
        openTime: '08:00',
        closeTime: '21:00',
        isLocalDraft: true,
      ),
    );
    expect(provider.all.length, before + 1);
    expect(provider.all.first.id, 'draft-1');
    expect(provider.byId('draft-1')?.name, 'Warung Baru');
  });

  test(
    'byIds menjaga urutan permintaan dan mengabaikan id tak dikenal',
    () async {
      await provider.load();
      final List<Warung> found = provider.byIds(<String>[
        'w02',
        'tidak-ada',
        'w01',
      ]);
      expect(found.map((Warung w) => w.id).toList(), <String>['w02', 'w01']);
    },
  );

  group('Fase 2 · budget, fokus peta, dan sorting', () {
    test('forBudget menyaring harga + kategori dan urut termurah', () async {
      await provider.load();

      final List<Warung> all = provider.forBudget(10000);
      expect(all, isNotEmpty);
      expect(all.every((Warung w) => w.priceMin <= 10000), isTrue);
      for (int i = 1; i < all.length; i++) {
        expect(all[i].priceMin, greaterThanOrEqualTo(all[i - 1].priceMin));
      }

      final List<Warung> minuman = provider.forBudget(
        10000,
        category: FoodCategory.minuman,
      );
      expect(
        minuman.every((Warung w) => w.category == FoodCategory.minuman),
        isTrue,
      );

      final List<Warung> limited = provider.forBudget(20000, limit: 3);
      expect(limited.length, 3);
    });

    test('forBudget kosong saat budget terlalu kecil', () async {
      await provider.load();
      expect(provider.forBudget(1), isEmpty);
    });

    test('focusOnMap menyimpan & membersihkan fokus peta', () async {
      await provider.load();
      expect(provider.mapFocusId, isNull);

      provider.focusOnMap('w06');
      expect(provider.mapFocusId, 'w06');

      // Tidak ada notifikasi berulang untuk id yang sama.
      int notifications = 0;
      provider.addListener(() => notifications++);
      provider.focusOnMap('w06');
      expect(notifications, 0);

      provider.clearMapFocus();
      expect(provider.mapFocusId, isNull);
      expect(notifications, 1);
    });

    test('sorting Termurah & Rating mengubah urutan hasil', () async {
      await provider.load();
      provider.setOrigin(
        const Coordinate(latitude: -7.4249, longitude: 109.2396),
      );

      provider.setSort(SortOption.cheapest);
      final List<Warung> cheapest = provider.results;
      for (int i = 1; i < cheapest.length; i++) {
        expect(
          cheapest[i].priceMin,
          greaterThanOrEqualTo(cheapest[i - 1].priceMin),
        );
      }

      provider.setSort(SortOption.topRated);
      final List<Warung> rated = provider.results;
      expect(rated.first.rating, greaterThanOrEqualTo(rated.last.rating));

      provider.setSort(SortOption.nearest);
      final List<Warung> nearest = provider.results;
      expect(
        nearest.first.distanceKm!,
        lessThanOrEqualTo(nearest.last.distanceKm!),
      );
    });

    test('filter harga + kategori + radius bisa direset', () async {
      await provider.load();
      provider.setOrigin(
        const Coordinate(latitude: -7.4249, longitude: 109.2396),
      );

      provider.setPriceRange(PriceRange.under10k);
      provider.toggleCategory(FoodCategory.bakso);
      provider.setRadius(1);

      expect(provider.hasActiveFilter, isTrue);
      expect(provider.activeFilterCount, greaterThan(0));
      expect(provider.results.every((Warung w) => w.priceMin <= 10000), isTrue);

      provider.resetFilters();
      expect(provider.hasActiveFilter, isFalse);
      expect(provider.category, FoodCategory.all);
      expect(provider.priceRange, PriceRange.all);
      expect(provider.radiusKm, isNull);
    });
  });
}
