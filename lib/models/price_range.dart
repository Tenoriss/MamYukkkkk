import 'package:mamyukk/core/ui.dart';

/// Filter kisaran harga (berdasarkan harga termurah warung).
enum PriceRange {
  all(id: 'all', label: 'Semua harga', icon: Icons.payments_rounded),
  under10k(
    id: 'under10k',
    label: 'Di bawah Rp 10 rb',
    icon: Icons.savings_rounded,
  ),
  mid(id: 'mid', label: 'Rp 10 rb – 20 rb', icon: Icons.local_dining_rounded),
  above20k(
    id: 'above20k',
    label: 'Di atas Rp 20 rb',
    icon: Icons.restaurant_rounded,
  );

  const PriceRange({required this.id, required this.label, required this.icon});

  final String id;
  final String label;
  final IconData icon;

  bool matches(int price) {
    switch (this) {
      case PriceRange.all:
        return true;
      case PriceRange.under10k:
        return price < 10000;
      case PriceRange.mid:
        return price >= 10000 && price < 20000;
      case PriceRange.above20k:
        return price >= 20000;
    }
  }
}
