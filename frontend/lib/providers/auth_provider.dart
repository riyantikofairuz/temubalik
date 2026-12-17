import 'package:flutter/foundation.dart';

import '../models/user_model.dart';
import '../services/api_exception.dart';
import '../services/auth_service.dart';
import '../services/token_storage.dart';

/// Status autentikasi aplikasi.
enum AuthStatus {
  /// Belum diperiksa (saat splash screen).
  unknown,

  /// Pengguna sudah masuk dan token valid.
  authenticated,

  /// Pengguna belum masuk / token tidak valid.
  unauthenticated,
}

/// Mengelola state autentikasi menggunakan Provider + ChangeNotifier.
///
/// Token hanya disimpan di [TokenStorage] (flutter_secure_storage) dan
/// di memori; tidak pernah ditampilkan di UI maupun dicetak ke log.
class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  final TokenStorage _tokenStorage;

  AuthProvider({AuthService? authService, TokenStorage? tokenStorage})
    : _authService = authService ?? AuthService(),
      _tokenStorage = tokenStorage ?? TokenStorage();

  AuthStatus _status = AuthStatus.unknown;
  UserModel? _user;
  String? _token;
  bool _isLoading = false;
  String? _errorMessage;

  AuthStatus get status => _status;
  UserModel? get user => _user;
  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Dipanggil saat aplikasi dibuka.
  ///
  /// Membaca token tersimpan lalu memvalidasinya lewat GET /api/me.
  /// - Token valid       -> authenticated.
  /// - Token 401/expired -> token dihapus, unauthenticated.
  /// - Error jaringan    -> unauthenticated, token tetap disimpan agar
  ///                        dapat dicoba lagi saat aplikasi dibuka kembali.
  Future<void> checkAuthStatus() async {
    final token = await _tokenStorage.readToken();

    if (token == null) {
      _setUnauthenticated();
      return;
    }

    try {
      final user = await _authService.me(token);
      _token = token;
      _user = user;
      _errorMessage = null;
      _status = AuthStatus.authenticated;
      notifyListeners();
    } on ApiException catch (e) {
      if (e.isUnauthorized || e.type == ApiErrorType.invalidResponse) {
        await _tokenStorage.deleteToken();
        _errorMessage = 'Sesi kamu telah berakhir. Silakan masuk kembali.';
      } else {
        _errorMessage = e.message;
      }
      _setUnauthenticated(keepError: true);
    } catch (_) {
      _errorMessage = 'Gagal memeriksa sesi login.';
      _setUnauthenticated(keepError: true);
    }
  }

  /// Login melalui POST /api/login.
  ///
  /// Mengembalikan `true` jika berhasil. Pesan kesalahan tersedia di
  /// [errorMessage]. Password tidak disimpan di mana pun.
  Future<bool> login({required String email, required String password}) async {
    if (_isLoading) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _authService.login(email: email, password: password);

      await _tokenStorage.saveToken(result.token);

      _token = result.token;
      _user = result.user;
      _status = AuthStatus.authenticated;
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _status = AuthStatus.unauthenticated;
      return false;
    } catch (_) {
      _errorMessage = 'Terjadi kesalahan saat masuk. Silakan coba lagi.';
      _status = AuthStatus.unauthenticated;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Logout melalui POST /api/logout lalu menghapus token lokal.
  ///
  /// Token lokal tetap dihapus walaupun request ke server gagal
  /// (misalnya offline atau token sudah kedaluwarsa), sehingga pengguna
  /// selalu benar-benar keluar dari aplikasi.
  Future<void> logout() async {
    final token = _token ?? await _tokenStorage.readToken();

    if (token != null) {
      try {
        await _authService.logout(token);
      } catch (_) {
        // Diabaikan: sesi lokal tetap dibersihkan di bawah.
      }
    }

    await _tokenStorage.deleteToken();
    _errorMessage = null;
    _setUnauthenticated();
  }

  /// Menangani token kedaluwarsa yang terdeteksi oleh request lain.
  Future<void> handleSessionExpired() async {
    await _tokenStorage.deleteToken();
    _errorMessage = 'Sesi kamu telah berakhir. Silakan masuk kembali.';
    _setUnauthenticated(keepError: true);
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  void _setUnauthenticated({bool keepError = false}) {
    _token = null;
    _user = null;
    if (!keepError) _errorMessage = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }
}
