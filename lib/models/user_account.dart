import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/core/utils/formatters.dart';

/// Akun pengguna Mamyukk.
///
/// Fase 2 masih **frontend-only**: akun disimpan di perangkat (SharedPreferences)
/// lewat [LocalAuthRepository]. Struktur ini sudah siap dipetakan ke tabel
/// `users` saat backend (Fase 3) dibuat.
@immutable
class UserAccount {
  const UserAccount({
    required this.id,
    required this.name,
    required this.email,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String email;
  final DateTime createdAt;

  /// Inisial untuk avatar (maks 2 huruf).
  String get initials => Formatters.initials(name);

  UserAccount copyWith({String? name, String? email}) => UserAccount(
    id: id,
    name: name ?? this.name,
    email: email ?? this.email,
    createdAt: createdAt,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'name': name,
    'email': email,
    'createdAt': createdAt.toIso8601String(),
  };

  factory UserAccount.fromJson(Map<String, Object?> json) => UserAccount(
    id: json['id'] as String? ?? '',
    name: json['name'] as String? ?? '',
    email: json['email'] as String? ?? '',
    createdAt:
        DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
  );
}
