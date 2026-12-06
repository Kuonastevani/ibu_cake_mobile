import 'package:flutter/foundation.dart';

class ApiConfig {
  static const String _envUrl = String.fromEnvironment('API_URL');
  static const Duration timeout = Duration(seconds: 12);

  static String get baseUrl {
    if (_envUrl.isNotEmpty) return _envUrl;
    if (kIsWeb) {
      return 'http://127.0.0.1:8080/api';
    }
    return 'http://192.168.0.112:8080/api';
  }
}
