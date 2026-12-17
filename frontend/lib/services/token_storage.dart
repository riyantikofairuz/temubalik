import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Penyimpanan Bearer token secara aman menggunakan flutter_secure_storage
/// (Android Keystore / iOS Keychain).
///
/// Hanya token yang disimpan. Password pengguna tidak pernah disimpan.
class TokenStorage {
  static const String _tokenKey = 'auth_token';

  final FlutterSecureStorage _storage;

  TokenStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  Future<String?> readToken() async {
    try {
      final token = await _storage.read(key: _tokenKey);
      return (token == null || token.isEmpty) ? null : token;
    } catch (_) {
      // Data storage rusak/tidak dapat dibaca: anggap tidak ada sesi.
      return null;
    }
  }

  Future<void> saveToken(String token) {
    return _storage.write(key: _tokenKey, value: token);
  }

  Future<void> deleteToken() async {
    try {
      await _storage.delete(key: _tokenKey);
    } catch (_) {
      // Abaikan: tidak ada yang perlu dihapus.
    }
  }
}
