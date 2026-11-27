enum UserRole { admin, penghuni }

class AppUser {
  final String nama;
  final String email;
  final UserRole role;

  const AppUser({required this.nama, required this.email, required this.role});

  String get roleLabel => role == UserRole.admin ? 'Admin' : 'Penghuni';

  AppUser copyWith({UserRole? role}) =>
      AppUser(nama: nama, email: email, role: role ?? this.role);
}
