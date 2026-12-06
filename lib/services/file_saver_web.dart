import 'package:url_launcher/url_launcher.dart';

Future<String> saveAndOpenBytes(
    List<int> bytes, String filename, String mimeType) async {
  final uri = Uri.dataFromBytes(bytes, mimeType: mimeType);
  await launchUrl(uri, mode: LaunchMode.platformDefault);
  return filename;
}
