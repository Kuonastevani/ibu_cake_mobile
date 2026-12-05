class ApiConfig {
  ApiConfig._();

  // Ganti ke IP lokal PC (mis. http://192.168.1.10:8080/api) saat uji di HP fisik via ADB/WiFi
  static const String baseUrl = 'http://10.0.2.2:8080/api';
  static const Duration timeout = Duration(seconds: 15);
}
