import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';

Widget buildPlatformImage(
  String path, {
  double? width,
  double? height,
  BoxFit fit = BoxFit.cover,
  Widget? fallback,
}) {
  final fb = fallback ?? const SizedBox.shrink();
  if (path.isEmpty) return fb;

  if (path.startsWith('data:image')) {
    try {
      final commaIdx = path.indexOf(',');
      if (commaIdx > 0) {
        final bytes = base64Decode(path.substring(commaIdx + 1));
        return Image.memory(
          bytes,
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (_, _, _) => fb,
        );
      }
    } catch (_) {
      return fb;
    }
  }

  if (path.startsWith('http://') || path.startsWith('https://')) {
    return Image.network(
      path,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, _, _) => fb,
    );
  }

  final file = File(path);
  if (!file.existsSync()) return fb;
  return Image.file(file, width: width, height: height, fit: fit);
}
