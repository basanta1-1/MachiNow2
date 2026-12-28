import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:machinow/src/domain/image_header.dart';

import 'helpers.dart';

Uint8List bytes(List<Object> parts) => Uint8List.fromList([
  for (final p in parts)
    if (p is String) ...p.codeUnits else if (p is List<int>) ...p else p as int,
]);

void main() {
  test('reads the size of the pictures phones send', () {
    expect(imageSize(base64Decode(tinyPng)), (width: 1, height: 1));
    // A JPEG with a comment and a table before its frame header.
    final jpeg = bytes([
      [0xFF, 0xD8, 0xFF, 0xFE, 0, 4, 1, 2],
      [0xFF, 0xC4, 0, 3, 9],
      [0xFF, 0xC2, 0, 11, 8, 0x03, 0x20, 0x04, 0x00, 1, 1, 1, 1],
    ]);
    expect(imageSize(jpeg), (width: 1024, height: 800));
    final webp = bytes([
      'RIFF',
      [0, 0, 0, 0],
      'WEBPVP8X',
      [10, 0, 0, 0, 0, 0, 0, 0],
      [0xFF, 0x03, 0, 0x1F, 0x03, 0],
    ]);
    expect(imageSize(webp), (width: 1024, height: 800));
    expect(
      imageSize(
        bytes([
          'GIF89a',
          [0, 4, 0x20, 3],
        ]),
      ),
      (width: 1024, height: 800),
    );
  });

  test('refuses what could fill a phone, and what is no picture', () {
    final huge = base64Decode(tinyPng);
    ByteData.sublistView(huge).setUint32(16, 20000);
    expect(isSafePhoto(huge), isFalse);
    expect(isSafePhoto(base64Decode(tinyPng)), isTrue);
    expect(isSafePhoto(Uint8List(0)), isFalse);
    expect(isSafePhoto(bytes(['hello, this is not a picture'])), isFalse);
    // Cut off in the middle of its header.
    expect(isSafePhoto(bytes([0xFF, 0xD8, 0xFF, 0xC0, 0])), isFalse);
    expect(isSafePhoto(bytes([0xFF, 0xD8, 0xFF, 0xFF])), isFalse);
  });
}
