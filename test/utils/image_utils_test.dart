import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:healthedconnectapp/utils/image_utils.dart';

void main() {
  group('imageProviderFromUrl', () {
    test('returns null for null url', () {
      expect(imageProviderFromUrl(null), isNull);
    });

    test('returns null for empty url', () {
      expect(imageProviderFromUrl(''), isNull);
    });

    test('returns MemoryImage for valid data URI', () {
      final bytes = [0xFF, 0xD8, 0xFF];
      final dataUri = 'data:image/jpeg;base64,${base64Encode(bytes)}';
      final result = imageProviderFromUrl(dataUri);
      expect(result, isA<MemoryImage>());
    });

    test('returns NetworkImage for http url', () {
      final result = imageProviderFromUrl('https://example.com/img.jpg');
      expect(result, isA<NetworkImage>());
    });

    test('returns null for invalid data URI', () {
      final result = imageProviderFromUrl('data:invalid');
      expect(result, isNull);
    });
  });

  group('buildImageFromUrl', () {
    testWidgets('renders Image.memory for data URI', (tester) async {
      final bytes = [0x89, 0x50, 0x4E, 0x47];
      final dataUri = 'data:image/png;base64,${base64Encode(bytes)}';

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: buildImageFromUrl(dataUri, width: 100, height: 100)),
        ),
      );

      expect(find.byType(Image), findsOneWidget);
    });

    testWidgets('renders Image.network for http url', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: buildImageFromUrl(
              'https://example.com/img.jpg',
              width: 100,
              height: 100,
            ),
          ),
        ),
      );

      expect(find.byType(Image), findsOneWidget);
    });

    testWidgets('renders fallback for invalid data URI', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: buildImageFromUrl('data:;;;invalid', width: 100, height: 100),
          ),
        ),
      );

      expect(find.byIcon(Icons.broken_image_outlined), findsOneWidget);
    });
  });
}
