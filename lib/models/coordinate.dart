import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/core/utils/distance_utils.dart';

/// Titik koordinat sederhana (immutable) yang dipakai lintas layer.
@immutable
class Coordinate {
  const Coordinate({required this.latitude, required this.longitude});

  factory Coordinate.fromJson(Map<String, dynamic> json) {
    return Coordinate(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
    );
  }

  final double latitude;
  final double longitude;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'latitude': latitude,
    'longitude': longitude,
  };

  Coordinate copyWith({double? latitude, double? longitude}) => Coordinate(
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
  );

  /// Jarak ke koordinat lain dalam kilometer (Haversine).
  double distanceToKm(Coordinate other) => GeoUtils.haversineKm(
    fromLat: latitude,
    fromLng: longitude,
    toLat: other.latitude,
    toLng: other.longitude,
  );

  bool get isValid => GeoUtils.isValidCoordinate(latitude, longitude);

  @override
  bool operator ==(Object other) =>
      other is Coordinate &&
      other.latitude == latitude &&
      other.longitude == longitude;

  @override
  int get hashCode => Object.hash(latitude, longitude);

  @override
  String toString() =>
      'Coordinate(${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)})';
}
