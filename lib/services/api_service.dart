import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants/api_config.dart';

typedef JsonObject = Map<String, dynamic>;

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class ApiService {
  String? _token;

  void setToken(String? token) {
    _token = token;
  }

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (_token != null && _token!.isNotEmpty)
          'Authorization': 'Bearer $_token',
      };

  Future<JsonObject> get(String path) async {
    try {
      final res = await http
          .get(Uri.parse('${ApiConfig.baseUrl}$path'), headers: _headers)
          .timeout(ApiConfig.timeout);
      return _handleResponse(res);
    } catch (e) {
      throw ApiException('Gagal terhubung ke server: $e');
    }
  }

  Future<JsonObject> post(String path, JsonObject body) async {
    try {
      final res = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}$path'),
            headers: _headers,
            body: jsonEncode(body),
          )
          .timeout(ApiConfig.timeout);
      return _handleResponse(res);
    } catch (e) {
      throw ApiException('Gagal mengirim data: $e');
    }
  }

  Future<JsonObject> put(String path, JsonObject body) async {
    try {
      final res = await http
          .put(
            Uri.parse('${ApiConfig.baseUrl}$path'),
            headers: _headers,
            body: jsonEncode(body),
          )
          .timeout(ApiConfig.timeout);
      return _handleResponse(res);
    } catch (e) {
      throw ApiException('Gagal memperbarui data: $e');
    }
  }

  Future<JsonObject> delete(String path) async {
    try {
      final res = await http
          .delete(Uri.parse('${ApiConfig.baseUrl}$path'), headers: _headers)
          .timeout(ApiConfig.timeout);
      return _handleResponse(res);
    } catch (e) {
      throw ApiException('Gagal menghapus data: $e');
    }
  }

  JsonObject _handleResponse(http.Response res) {
    final decoded = res.body.isNotEmpty
        ? jsonDecode(res.body) as JsonObject
        : <String, dynamic>{};
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return decoded;
    }
    throw ApiException(
      decoded['message']?.toString() ?? 'Terjadi kesalahan (${res.statusCode})',
      statusCode: res.statusCode,
    );
  }}


