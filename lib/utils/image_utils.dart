import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';

ImageProvider? imageProviderFromUrl(String? url) {
  if (url == null || url.isEmpty) return null;
  if (url.startsWith('data:')) {
    final bytes = _decodeDataUri(url);
    if (bytes == null) return null;
    return MemoryImage(bytes);
  }
  return NetworkImage(url);
}

Widget buildImageFromUrl(
  String url, {
  double? width,
  double? height,
  BoxFit fit = BoxFit.cover,
  Widget Function(BuildContext, Object, StackTrace?)? errorBuilder,
}) {
  if (url.startsWith('data:')) {
    final bytes = _decodeDataUri(url);
    if (bytes == null) {
      return _fallback(width, height);
    }
    return Image.memory(
      bytes,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: errorBuilder ?? (_, _, _) => _fallback(width, height),
    );
  }
  return Image.network(
    url,
    width: width,
    height: height,
    fit: fit,
    errorBuilder: errorBuilder ?? (_, _, _) => _fallback(width, height),
  );
}

Uint8List? _decodeDataUri(String dataUri) {
  try {
    final base64Str = dataUri.split(',').last;
    return base64Decode(base64Str);
  } catch (_) {
    return null;
  }
}

Widget _fallback(double? width, double? height) {
  return Container(
    width: width,
    height: height,
    color: const Color(0xFFE8ECF4),
    child: const Center(
      child: Icon(Icons.broken_image_outlined, size: 36, color: Colors.grey),
    ),
  );
}
