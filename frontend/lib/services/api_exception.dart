/// Jenis kesalahan yang dapat terjadi saat berkomunikasi dengan API.
enum ApiErrorType {
  /// Tidak ada koneksi / server tidak dapat dihubungi.
  network,

  /// Request melebihi batas waktu.
  timeout,

  /// HTTP 401: kredensial salah, token tidak valid, atau kedaluwarsa.
  unauthorized,

  /// HTTP 403: tidak memiliki hak akses.
  forbidden,

  /// HTTP 422: data yang dikirim tidak lolos validasi.
  validation,

  /// HTTP 5xx: kesalahan di sisi server.
  server,

  /// Respons tidak berformat JSON atau strukturnya tidak sesuai.
  invalidResponse,

  /// Kesalahan lain yang tidak terduga.
  unknown,
}

/// Exception terstruktur untuk seluruh error API.
///
/// [message] selalu berupa pesan yang aman untuk ditampilkan ke pengguna
/// (tidak memuat token maupun detail teknis sensitif).
class ApiException implements Exception {
  final String message;
  final ApiErrorType type;
  final int? statusCode;

  const ApiException(this.message, {required this.type, this.statusCode});

  bool get isUnauthorized => type == ApiErrorType.unauthorized;

  @override
  String toString() => 'ApiException($type, $statusCode): $message';
}
