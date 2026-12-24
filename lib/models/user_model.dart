/// Peran pengguna dalam aplikasi.
enum UserRole {
  student,
  teacher,
}

/// Model data pengguna (Siswa atau Guru/Admin).
class UserModel {
  const UserModel({
    required this.id,
    required this.name,
    required this.identifier,
    required this.role,
    required this.className,
    required this.email,
    required this.phone,
  });

  final String id;
  final String name;
  final String identifier; // NIS atau NIP
  final UserRole role;
  final String className;
  final String email;
  final String phone;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return 'U';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }
}
