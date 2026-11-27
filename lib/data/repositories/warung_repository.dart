import 'package:mamyukk/data/mock_data/mock_warungs.dart';
import 'package:mamyukk/models/warung.dart';

/// Kontrak sumber data warung.
///
/// UI hanya bergantung pada interface ini, sehingga Fase 2 cukup membuat
/// implementasi `ApiWarungRepository` (PHP REST API) tanpa menyentuh UI.
abstract class WarungRepository {
  /// Mengambil seluruh warung.
  Future<List<Warung>> fetchWarungs();

  /// Menyimpan warung baru. Fase 1: hanya ke state lokal.
  Future<Warung> addWarung(Warung warung);
}

/// Implementasi mock (Fase 1) dengan latensi buatan agar state loading teruji.
class MockWarungRepository implements WarungRepository {
  MockWarungRepository({
    List<Warung>? seed,
    this.latency = const Duration(milliseconds: 240),
  }) : _items = List<Warung>.of(seed ?? MockWarungs.all);

  final List<Warung> _items;
  final Duration latency;

  @override
  Future<List<Warung>> fetchWarungs() async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
    return List<Warung>.unmodifiable(_items);
  }

  @override
  Future<Warung> addWarung(Warung warung) async {
    _items.insert(0, warung);
    return warung;
  }
}
