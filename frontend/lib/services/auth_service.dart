import '../models/user_model.dart';
import 'api_client.dart';
import 'api_exception.dart';

/// Hasil login: token Sanctum dan data pengguna.
class LoginResult {
  final String token;
  final UserModel user;

  const LoginResult({required this.token, required this.user});
}

/// Service untuk endpoint autentikasi Laravel Sanctum.
class AuthService {
  final ApiClient _api;

  AuthService({ApiClient? apiClient}) : _api = apiClient ?? ApiClient();

  /// POST /api/login
  Future<LoginResult> login({
    required String email,
    required String password,
  }) async {
    final data = await _api.post(
      '/login',
      body: {'email': email, 'password': password},
    );

    final token = data['token'];
    final tokenType = data['token_type'];

    if (data['success'] != true ||
        token is! String ||
        token.isEmpty ||
        (tokenType != null && tokenType != 'Bearer')) {
      throw const ApiException(
        'Respons login dari server tidak valid.',
        type: ApiErrorType.invalidResponse,
      );
    }

    return LoginResult(token: token, user: _parseUser(data));
  }

  /// GET /api/me
  Future<UserModel> me(String token) async {
    final data = await _api.get('/me', token: token);
    return _parseUser(data);
  }

  /// POST /api/logout
  Future<void> logout(String token) async {
    await _api.post('/logout', token: token);
  }

  UserModel _parseUser(Map<String, dynamic> data) {
    final user = data['user'];

    if (user is! Map<String, dynamic>) {
      throw const ApiException(
        'Data pengguna dari server tidak valid.',
        type: ApiErrorType.invalidResponse,
      );
    }

    try {
      return UserModel.fromJson(user);
    } on FormatException catch (e) {
      throw ApiException(e.message, type: ApiErrorType.invalidResponse);
    }
  }
}
