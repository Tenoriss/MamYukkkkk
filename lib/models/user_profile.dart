import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/core/ui.dart';

/// Profil pengguna sederhana (Fase 1 tanpa autentikasi).
@immutable
class UserProfile {
  const UserProfile({
    this.name = AppDefaults.guestName,
    this.city = AppDefaults.city,
    this.isStudent = true,
  });

  final String name;
  final String city;
  final bool isStudent;

  String get roleLabel => isStudent ? 'Mahasiswa' : 'Foodies';

  UserProfile copyWith({String? name, String? city, bool? isStudent}) =>
      UserProfile(
        name: name ?? this.name,
        city: city ?? this.city,
        isStudent: isStudent ?? this.isStudent,
      );
}
