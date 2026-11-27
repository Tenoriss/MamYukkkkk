import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/models/warung.dart';
import 'package:mamyukk/models/warung_order.dart';
import 'package:mamyukk/services/storage_service.dart';

/// Riwayat pesanan **lokal** (belum ada backend pada Fase 2).
class OrderProvider extends ChangeNotifier {
  OrderProvider({StorageService? storage})
    : _storage = storage ?? StorageService();

  final StorageService _storage;
  List<WarungOrder> _orders = const <WarungOrder>[];
  bool _isLoaded = false;

  List<WarungOrder> get orders => _orders;
  bool get isLoaded => _isLoaded;
  int get count => _orders.length;
  bool get isEmpty => _orders.isEmpty;

  /// Total estimasi seluruh pesanan (batas bawah).
  int get totalMin =>
      _orders.fold<int>(0, (int sum, WarungOrder o) => sum + o.totalMin);

  Future<void> load() async {
    final List<Map<String, Object?>> raw = await _storage.orders();
    _orders = raw.map(WarungOrder.fromJson).toList(growable: false);
    _isLoaded = true;
    notifyListeners();
  }

  /// Membuat pesanan baru (paling baru di atas).
  Future<WarungOrder> create({
    required Warung warung,
    required int quantity,
    String note = '',
  }) async {
    final WarungOrder order = WarungOrder.create(
      warung: warung,
      quantity: quantity,
      note: note,
    );
    _orders = <WarungOrder>[order, ..._orders];
    await _persist();
    notifyListeners();
    return order;
  }

  Future<void> remove(String id) async {
    _orders = _orders
        .where((WarungOrder order) => order.id != id)
        .toList(growable: false);
    await _persist();
    notifyListeners();
  }

  Future<void> clear() async {
    _orders = const <WarungOrder>[];
    await _persist();
    notifyListeners();
  }

  Future<void> _persist() =>
      _storage.saveOrders(_orders.map((WarungOrder o) => o.toJson()).toList());
}
