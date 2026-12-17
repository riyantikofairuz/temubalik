/// Model data pengguna yang diterima dari Laravel API.
///
/// Sesuai kontrak response backend:
/// `{"id": 1, "name": "...", "email": "...", "role": "user"}`
class UserModel {
  final int id;
  final String name;
  final String email;
  final String role;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  bool get isAdmin => role == 'admin';

  /// Membuat [UserModel] dari JSON.
  ///
  /// Melempar [FormatException] jika field wajib tidak ada atau tipenya
  /// tidak sesuai, sehingga respons API yang rusak dapat ditangani.
  factory UserModel.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final id = rawId is int ? rawId : int.tryParse('${rawId ?? ''}');

    final name = json['name'];
    final email = json['email'];
    final role = json['role'];

    if (id == null || name is! String || email is! String) {
      throw const FormatException('Data pengguna dari server tidak valid.');
    }

    return UserModel(
      id: id,
      name: name,
      email: email,
      role: role is String && role.isNotEmpty ? role : 'user',
    );
  }
}
