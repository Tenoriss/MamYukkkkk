import 'package:mamyukk/core/ui.dart';

/// Opsi pengurutan daftar warung.
enum SortOption {
  nearest(id: 'nearest', label: 'Terdekat', icon: Icons.near_me_rounded),
  cheapest(id: 'cheapest', label: 'Termurah', icon: Icons.savings_rounded),
  topRated(
    id: 'top_rated',
    label: 'Rating tertinggi',
    icon: Icons.star_rounded,
  );

  const SortOption({required this.id, required this.label, required this.icon});

  final String id;
  final String label;
  final IconData icon;
}
