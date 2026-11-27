import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/core/utils/formatters.dart';
import 'package:mamyukk/models/warung.dart';

/// Status pesanan pada Fase 2 (belum ada backend, jadi tidak ada status server).
enum OrderStatus {
  draftLocal('Draft lokal');

  const OrderStatus(this.label);

  final String label;
}

/// Pesanan sederhana ke sebuah warung.
///
/// Disimpan **lokal** di perangkat dan ditandai demo: tidak ada pengiriman ke
/// server maupun ke warung pada Fase 2.
@immutable
class WarungOrder {
  const WarungOrder({
    required this.id,
    required this.warungId,
    required this.warungName,
    required this.quantity,
    required this.note,
    required this.unitPriceMin,
    required this.unitPriceMax,
    required this.createdAt,
    this.status = OrderStatus.draftLocal,
  });

  final String id;
  final String warungId;
  final String warungName;
  final int quantity;
  final String note;
  final int unitPriceMin;
  final int unitPriceMax;
  final DateTime createdAt;
  final OrderStatus status;

  int get totalMin => unitPriceMin * quantity;
  int get totalMax => unitPriceMax * quantity;

  String get totalLabel => Formatters.priceRange(totalMin, totalMax);

  String get quantityLabel => '$quantity porsi';

  String get createdAtLabel => Formatters.relativeTime(createdAt);

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'warungId': warungId,
    'warungName': warungName,
    'quantity': quantity,
    'note': note,
    'unitPriceMin': unitPriceMin,
    'unitPriceMax': unitPriceMax,
    'createdAt': createdAt.toIso8601String(),
    'status': status.name,
  };

  factory WarungOrder.fromJson(Map<String, Object?> json) {
    final String statusName = json['status'] as String? ?? 'draftLocal';
    return WarungOrder(
      id: json['id'] as String? ?? '',
      warungId: json['warungId'] as String? ?? '',
      warungName: json['warungName'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      note: json['note'] as String? ?? '',
      unitPriceMin: (json['unitPriceMin'] as num?)?.toInt() ?? 0,
      unitPriceMax: (json['unitPriceMax'] as num?)?.toInt() ?? 0,
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      status: OrderStatus.values.firstWhere(
        (OrderStatus s) => s.name == statusName,
        orElse: () => OrderStatus.draftLocal,
      ),
    );
  }

  /// Membuat pesanan baru dari warung + jumlah porsi.
  factory WarungOrder.create({
    required Warung warung,
    required int quantity,
    String note = '',
    DateTime? now,
  }) {
    final DateTime timestamp = now ?? DateTime.now();
    return WarungOrder(
      id: 'ord-${timestamp.microsecondsSinceEpoch}',
      warungId: warung.id,
      warungName: warung.name,
      quantity: quantity,
      note: note.trim(),
      unitPriceMin: warung.priceMin,
      unitPriceMax: warung.priceMax,
      createdAt: timestamp,
    );
  }
}
