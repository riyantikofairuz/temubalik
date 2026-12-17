/// Konfigurasi koneksi ke Laravel REST API.
class ApiConfig {
  ApiConfig._();

  /// Base URL untuk Android Emulator.
  /// `10.0.2.2` adalah alamat localhost komputer host dari dalam emulator.
  static const String baseUrl = 'http://10.0.2.2:8000/api';

  /// Batas waktu maksimal setiap request.
  static const Duration timeout = Duration(seconds: 15);
}
