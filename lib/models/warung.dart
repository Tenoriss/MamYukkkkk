import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/core/utils/formatters.dart';
import 'package:mamyukk/core/utils/time_utils.dart';
import 'package:mamyukk/models/coordinate.dart';
import 'package:mamyukk/models/food_category.dart';

/// Model data warung makan.
///
/// Struktur field sengaja dibuat 1:1 dengan rencana tabel/endpoint backend
/// Fase 2 sehingga `fromJson`/`toJson` bisa langsung dipakai:
///
/// ```json
/// {
///   "id": 1, "name": "...", "address": "...", "latitude": -7.42,
///   "longitude": 109.23, "category": "bakso", "price_min": 10000,
///   "price_max": 18000, "description": "...", "image_url": "...",
///   "open_time": "09:00", "close_time": "21:00",
///   "rating": 4.7, "review_count": 214, "tags": ["..."],
///   "student_friendly": true
/// }
/// ```
@immutable
class Warung {
  const Warung({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.categoryId,
    required this.priceMin,
    required this.priceMax,
    required this.description,
    required this.imageAsset,
    required this.openTime,
    required this.closeTime,
    this.rating = 0,
    this.reviewCount = 0,
    this.tags = const <String>[],
    this.studentFriendly = false,
    this.distanceKm,
    this.isLocalDraft = false,
  });

  /// Membaca payload API (snake_case).
  factory Warung.fromJson(Map<String, dynamic> json) {
    return Warung(
      id: json['id'].toString(),
      name: json['name'] as String? ?? '',
      address: json['address'] as String? ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
      categoryId: json['category'] as String? ?? FoodCategory.all.id,
      priceMin: (json['price_min'] as num?)?.toInt() ?? 0,
      priceMax: (json['price_max'] as num?)?.toInt() ?? 0,
      description: json['description'] as String? ?? '',
      imageAsset: json['image_url'] as String? ?? '',
      openTime: json['open_time'] as String? ?? '08:00',
      closeTime: json['close_time'] as String? ?? '21:00',
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      reviewCount: (json['review_count'] as num?)?.toInt() ?? 0,
      tags:
          (json['tags'] as List<dynamic>?)
              ?.map((dynamic tag) => tag.toString())
              .toList() ??
          const <String>[],
      studentFriendly: json['student_friendly'] as bool? ?? false,
    );
  }

  final String id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final String categoryId;
  final int priceMin;
  final int priceMax;
  final String description;

  /// Path aset lokal (Fase 1) atau URL gambar (Fase 2).
  final String imageAsset;
  final String openTime;
  final String closeTime;
  final double rating;
  final int reviewCount;
  final List<String> tags;
  final bool studentFriendly;

  /// Diisi runtime oleh [WarungProvider] (tidak diserialisasi).
  final double? distanceKm;

  /// True untuk warung yang ditambahkan lewat form (belum ada di server).
  final bool isLocalDraft;

  static const Object _unset = Object();

  Coordinate get coordinate =>
      Coordinate(latitude: latitude, longitude: longitude);

  FoodCategory get category => FoodCategory.fromId(categoryId);

  String get categoryLabel => category.label;

  /// `Rp 10.000 – Rp 18.000`
  String get priceLabel => Formatters.priceRange(priceMin, priceMax);

  /// Harga acuan untuk filter/budget (harga termurah).
  int get priceAnchor => priceMin;

  bool get hasDistance => distanceKm != null;

  String get distanceLabel => distanceKm == null
      ? 'Jarak belum dihitung'
      : Formatters.distance(distanceKm!);

  double get ratingValue => rating;

  String get ratingLabel => Formatters.rating(rating);

  String get reviewLabel =>
      reviewCount > 0 ? '$reviewCount ulasan' : 'Belum ada ulasan';

  String get hoursLabel => TimeUtils.hoursLabel(openTime, closeTime);

  bool isOpenAt(DateTime time) =>
      TimeUtils.isOpenAt(open: openTime, close: closeTime, at: time);

  bool get isOpenNow => isOpenAt(DateTime.now());

  /// Apakah warung ini buka di jam begadang (21:00 – 04:00 pagi).
  bool get isOpenForBegadang =>
      TimeUtils.isOpenForBegadang(open: openTime, close: closeTime);

  /// Apakah warung ini buka larut malam (≥ 23:00 atau lewat tengah malam).
  bool get isOpenLateNight =>
      TimeUtils.isOpenLateNight(open: openTime, close: closeTime);

  String get openStatusLabel => isOpenNow ? 'Buka sekarang' : 'Tutup';

  /// True jika warung mengarah ke aset lokal aplikasi.
  bool get hasLocalAsset => imageAsset.startsWith('assets/');

  Warung withDistance(double? km) => copyWith(distanceKm: km);

  Warung copyWith({
    String? id,
    String? name,
    String? address,
    double? latitude,
    double? longitude,
    String? categoryId,
    int? priceMin,
    int? priceMax,
    String? description,
    String? imageAsset,
    String? openTime,
    String? closeTime,
    double? rating,
    int? reviewCount,
    List<String>? tags,
    bool? studentFriendly,
    Object? distanceKm = _unset,
    bool? isLocalDraft,
  }) {
    return Warung(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      categoryId: categoryId ?? this.categoryId,
      priceMin: priceMin ?? this.priceMin,
      priceMax: priceMax ?? this.priceMax,
      description: description ?? this.description,
      imageAsset: imageAsset ?? this.imageAsset,
      openTime: openTime ?? this.openTime,
      closeTime: closeTime ?? this.closeTime,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      tags: tags ?? this.tags,
      studentFriendly: studentFriendly ?? this.studentFriendly,
      distanceKm: identical(distanceKm, _unset)
          ? this.distanceKm
          : distanceKm as double?,
      isLocalDraft: isLocalDraft ?? this.isLocalDraft,
    );
  }

  /// Payload siap kirim ke API (Fase 2).
  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'name': name,
    'address': address,
    'latitude': latitude,
    'longitude': longitude,
    'category': categoryId,
    'price_min': priceMin,
    'price_max': priceMax,
    'description': description,
    'image_url': imageAsset,
    'open_time': openTime,
    'close_time': closeTime,
    'rating': rating,
    'review_count': reviewCount,
    'tags': tags,
    'student_friendly': studentFriendly,
  };

  @override
  bool operator ==(Object other) =>
      other is Warung && other.id == id && other.distanceKm == distanceKm;

  @override
  int get hashCode => Object.hash(id, distanceKm);

  @override
  String toString() => 'Warung($id, $name, $distanceKm km)';
}
