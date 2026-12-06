import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

class CloudinaryService {
  static const String cloudName = 'eco4aq1z';
  static const String uploadPreset = 'ibu_cake_unsigned';

  static Future<String> uploadImage({
    required Uint8List bytes,
    required String filename,
    String folder = 'ibu_cake/products',
  }) async {
    final uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
    );
    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = uploadPreset
      ..fields['folder'] = folder
      ..files.add(
        http.MultipartFile.fromBytes(
          'file',
          bytes,
          filename: filename.isEmpty ? 'product.jpg' : filename,
        ),
      );

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final secureUrl = data['secure_url']?.toString();
      if (secureUrl != null && secureUrl.isNotEmpty) {
        return secureUrl;
      }
      throw Exception('URL gambar tidak ditemukan dari Cloudinary.');
    } else {
      throw Exception(
        'Gagal upload ke Cloudinary (${response.statusCode}): ${response.body}',
      );
    }
  }
}
