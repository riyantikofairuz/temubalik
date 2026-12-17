import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'api_config.dart';
import 'api_exception.dart';

/// HTTP client sederhana untuk Laravel REST API.
///
/// - Selalu mengirim `Accept: application/json` agar Laravel membalas JSON.
/// - Menambahkan header `Authorization: Bearer <token>` bila token diberikan.
/// - Mengubah seluruh kegagalan (jaringan, timeout, status HTTP, JSON rusak)
///   menjadi [ApiException] dengan pesan yang ramah pengguna.
/// - Tidak pernah mencetak token ke log.
class ApiClient {
  final http.Client _client;
  final String baseUrl;

  ApiClient({http.Client? client, this.baseUrl = ApiConfig.baseUrl})
    : _client = client ?? http.Client();

  Future<Map<String, dynamic>> get(String path, {String? token}) {
    return _send(() => _client.get(_uri(path), headers: _headers(token)));
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
    String? token,
  }) {
    return _send(
      () => _client.post(
        _uri(path),
        headers: _headers(token),
        body: body == null ? null : jsonEncode(body),
      ),
    );
  }

  Uri _uri(String path) => Uri.parse('$baseUrl$path');

  Map<String, String> _headers(String? token) {
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<Map<String, dynamic>> _send(
    Future<http.Response> Function() request,
  ) async {
    final http.Response response;

    try {
      response = await request().timeout(ApiConfig.timeout);
    } on TimeoutException {
      throw const ApiException(
        'Koneksi ke server terlalu lama. Silakan coba lagi.',
        type: ApiErrorType.timeout,
      );
    } on SocketException {
      throw const ApiException(
        'Tidak dapat terhubung ke server. Periksa koneksi internet dan '
        'pastikan server berjalan.',
        type: ApiErrorType.network,
      );
    } on http.ClientException {
      throw const ApiException(
        'Tidak dapat terhubung ke server. Periksa koneksi internet dan '
        'pastikan server berjalan.',
        type: ApiErrorType.network,
      );
    }

    final data = _decode(response);
    final status = response.statusCode;

    if (status >= 200 && status < 300) {
      if (data == null) {
        throw ApiException(
          'Respons server tidak valid.',
          type: ApiErrorType.invalidResponse,
          statusCode: status,
        );
      }
      return data;
    }

    throw _errorFor(status, data);
  }

  /// Mendekode body JSON. Mengembalikan null jika body bukan objek JSON.
  Map<String, dynamic>? _decode(http.Response response) {
    if (response.body.isEmpty) return null;

    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      return decoded is Map<String, dynamic> ? decoded : null;
    } on FormatException {
      return null;
    }
  }

  ApiException _errorFor(int status, Map<String, dynamic>? data) {
    final serverMessage = data?['message'];
    final message = serverMessage is String && serverMessage.isNotEmpty
        ? serverMessage
        : null;

    switch (status) {
      case 401:
        return ApiException(
          message ?? 'Sesi tidak valid. Silakan masuk kembali.',
          type: ApiErrorType.unauthorized,
          statusCode: status,
        );
      case 403:
        return ApiException(
          message ?? 'Kamu tidak memiliki akses ke fitur ini.',
          type: ApiErrorType.forbidden,
          statusCode: status,
        );
      case 422:
        return ApiException(
          _firstValidationError(data) ?? message ?? 'Data tidak valid.',
          type: ApiErrorType.validation,
          statusCode: status,
        );
      default:
        if (status >= 500) {
          return ApiException(
            'Terjadi kesalahan pada server. Silakan coba lagi nanti.',
            type: ApiErrorType.server,
            statusCode: status,
          );
        }
        return ApiException(
          message ?? 'Terjadi kesalahan (kode $status).',
          type: data == null
              ? ApiErrorType.invalidResponse
              : ApiErrorType.unknown,
          statusCode: status,
        );
    }
  }

  /// Mengambil pesan validasi pertama dari format error 422 Laravel:
  /// `{"message": "...", "errors": {"email": ["..."]}}`
  String? _firstValidationError(Map<String, dynamic>? data) {
    final errors = data?['errors'];
    if (errors is! Map) return null;

    for (final value in errors.values) {
      if (value is List && value.isNotEmpty && value.first is String) {
        return value.first as String;
      }
    }
    return null;
  }
}
