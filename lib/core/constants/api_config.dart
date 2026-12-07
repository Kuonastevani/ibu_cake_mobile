import 'package:flutter/foundation.dart';

class ApiConfig {
  static const String _envUrl = String.fromEnvironment('API_URL');
  static const Duration timeout = Duration(seconds: 30);

  static String get baseUrl {
    if (_envUrl.isNotEmpty) return _envUrl;
    if (kIsWeb) {
      return 'https://ibucakemobile-production.up.railway.app';
    }
    return 'https://ibucakemobile-production.up.railway.app';
  }
}
