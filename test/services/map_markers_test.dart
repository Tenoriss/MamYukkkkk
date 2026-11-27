import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:mamyukk/data/mock_data/mock_warungs.dart';
import 'package:mamyukk/models/coordinate.dart';
import 'package:mamyukk/models/warung.dart';
import 'package:mamyukk/services/map_marker_service.dart';
import 'package:mamyukk/services/maps_launcher.dart';

void main() {
  final List<Warung> warungs = <Warung>[
    MockWarungs.all[0].withDistance(0.4),
    MockWarungs.all[1].withDistance(1.2),
  ];

  group('MapMarkerService', () {
    test('membuat marker untuk tiap warung', () {
      final Set<Marker> markers = MapMarkerService.build(
        warungs: warungs,
        icons: MapMarkerIcons.fallback,
      );

      expect(markers.length, warungs.length);
      expect(
        markers.map((Marker m) => m.markerId.value),
        containsAll(<String>[warungs[0].id, warungs[1].id]),
      );
      final Marker first = markers.firstWhere(
        (Marker m) => m.markerId.value == warungs[0].id,
      );
      expect(first.position.latitude, warungs[0].latitude);
      expect(first.position.longitude, warungs[0].longitude);
      expect(first.anchor, const Offset(0.5, 0.97));
      expect(first.infoWindow.title, warungs[0].name);
      expect(first.infoWindow.snippet, contains('Rp'));
    });

    test('marker pengguna ditambahkan bila origin tersedia', () {
      final Set<Marker> withOrigin = MapMarkerService.build(
        warungs: warungs,
        icons: MapMarkerIcons.fallback,
        origin: const Coordinate(latitude: -7.4249, longitude: 109.2396),
      );
      expect(withOrigin.length, warungs.length + 1);
      expect(
        withOrigin.map((Marker m) => m.markerId.value),
        contains(MapMarkerService.userMarkerId),
      );

      final Set<Marker> withoutOrigin = MapMarkerService.build(
        warungs: warungs,
        icons: MapMarkerIcons.fallback,
      );
      expect(
        withoutOrigin.map((Marker m) => m.markerId.value),
        isNot(contains(MapMarkerService.userMarkerId)),
      );
    });

    test('marker terpilih memakai ikon aktif & z-index lebih tinggi', () {
      final MapMarkerIcons icons = MapMarkerIcons.fallback;
      final Set<Marker> markers = MapMarkerService.build(
        warungs: warungs,
        icons: icons,
        selectedId: warungs[1].id,
      );

      final Marker selected = markers.firstWhere(
        (Marker m) => m.markerId.value == warungs[1].id,
      );
      final Marker other = markers.firstWhere(
        (Marker m) => m.markerId.value == warungs[0].id,
      );
      expect(identical(selected.icon, icons.warungActive), isTrue);
      expect(identical(other.icon, icons.warung), isTrue);
      expect(selected.zIndexInt, greaterThan(other.zIndexInt));
    });

    test('tap marker meneruskan id warung', () {
      String? tapped;
      final Set<Marker> markers = MapMarkerService.build(
        warungs: warungs,
        icons: MapMarkerIcons.fallback,
        onWarungTap: (String id) => tapped = id,
      );

      markers
          .firstWhere((Marker m) => m.markerId.value == warungs[0].id)
          .onTap
          ?.call();
      expect(tapped, warungs[0].id);
    });
  });

  group('MapsLauncher URL', () {
    test('URL petunjuk arah memuat tujuan & mode berkendara', () {
      final Uri uri = MapsLauncher.directionsUri(warungs[0]);
      expect(uri.host, 'www.google.com');
      expect(uri.queryParameters['destination'], contains('-7.'));
      expect(uri.queryParameters['travelmode'], 'driving');
    });

    test('URL pin memuat nama warung & koordinat', () {
      final Uri uri = MapsLauncher.pinUri(warungs[0]);
      expect(uri.queryParameters['query'], warungs[0].name);
      expect(uri.queryParameters['center'], contains(','));
    });
  });
}
