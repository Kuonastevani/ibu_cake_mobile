import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class LocalImageView extends StatelessWidget {
  final String? path;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget? fallback;
  final Widget? placeholder;

  const LocalImageView({
    super.key,
    required this.path,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.fallback,
    this.placeholder,
  });

  @override
  Widget build(BuildContext context) {
    final defaultFallback = fallback ??
        placeholder ??
        Container(
          width: width,
          height: height,
          color: const Color(0xFFFFF3E0),
          alignment: Alignment.center,
          child: const Icon(
            Icons.cake_rounded,
            color: Color(0xFFFB8500),
            size: 28,
          ),
        );

    final raw = path?.trim() ?? '';
    if (raw.isEmpty) return defaultFallback;

    if (raw.startsWith('data:image')) {
      final commaIdx = raw.indexOf(',');
      if (commaIdx > 0) {
        try {
          final bytes = base64Decode(raw.substring(commaIdx + 1));
          return Image.memory(
            bytes,
            width: width,
            height: height,
            fit: fit,
            errorBuilder: (_, _, _) => defaultFallback,
          );
        } catch (_) {
          return defaultFallback;
        }
      }
    }

    if (kIsWeb ||
        raw.startsWith('http://') ||
        raw.startsWith('https://') ||
        raw.startsWith('blob:')) {
      return Image.network(
        raw,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, _, _) => defaultFallback,
      );
    }

    return Image.file(
      File(raw),
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, _, _) => defaultFallback,
    );
  }
}
