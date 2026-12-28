import 'dart:typed_data';

/// The app sends photos about 1000 pixels wide.
const maxPhotoSide = 4096;

/// True for a picture every phone can open. A tiny file can hold a picture so
/// large that opening it fills a phone's memory.
bool isSafePhoto(Uint8List bytes) => switch (imageSize(bytes)) {
  (:final width, :final height) =>
    width > 0 && height > 0 && width <= maxPhotoSide && height <= maxPhotoSide,
  null => false,
};

/// The width and height written at the start of a PNG, JPEG, WebP or GIF, or
/// null for anything else. Reads the header only.
({int width, int height})? imageSize(Uint8List bytes) {
  final file = _Header(bytes);
  return _png(file) ?? _jpeg(file) ?? _gif(file) ?? _webp(file);
}

/// Bytes past the end count as zero. Reading them would throw different errors
/// on the web and on phones.
class _Header {
  const _Header(this._bytes);

  final Uint8List _bytes;

  int get length => _bytes.length;
  int operator [](int at) => at < _bytes.length ? _bytes[at] : 0;
  int big16(int at) => this[at] << 8 | this[at + 1];
  int little16(int at) => this[at] | this[at + 1] << 8;
  int little24(int at) => little16(at) | this[at + 2] << 16;

  bool has(List<int> expected, [int at = 0]) {
    for (var i = 0; i < expected.length; i++) {
      if (this[at + i] != expected[i]) return false;
    }
    return true;
  }
}

({int width, int height})? _png(_Header file) {
  if (!file.has(const [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A])) return null;
  int big32(int at) => file.big16(at) * 0x10000 + file.big16(at + 2);
  return (width: big32(16), height: big32(20));
}

({int width, int height})? _gif(_Header file) =>
    file.has('GIF8'.codeUnits) ? (width: file.little16(6), height: file.little16(8)) : null;

({int width, int height})? _jpeg(_Header file) {
  if (!file.has(const [0xFF, 0xD8])) return null;
  var at = 2;
  while (at < file.length) {
    if (file[at] != 0xFF) return null;
    // Any number of FF bytes may come before a marker.
    while (file[at] == 0xFF) {
      at++;
    }
    final marker = file[at++];
    // C4, C8 and CC are tables; every other C0 to CF is the frame header.
    if (marker >= 0xC0 && marker <= 0xCF && !const {0xC4, 0xC8, 0xCC}.contains(marker)) {
      return (width: file.big16(at + 5), height: file.big16(at + 3));
    }
    final size = file.big16(at);
    if (size < 2) return null;
    at += size;
  }
  return null;
}

({int width, int height})? _webp(_Header file) {
  if (!file.has('RIFF'.codeUnits) || !file.has('WEBP'.codeUnits, 8)) return null;
  if (file.has('VP8X'.codeUnits, 12)) {
    return (width: file.little24(24) + 1, height: file.little24(27) + 1);
  }
  if (file.has('VP8L'.codeUnits, 12)) {
    // 14 bits of width, then 14 bits of height.
    final width = file.little16(21) & 0x3FFF;
    final height = file.little24(22) >> 6 & 0x3FFF;
    return (width: width + 1, height: height + 1);
  }
  if (file.has('VP8 '.codeUnits, 12)) {
    return (width: file.little16(26) & 0x3FFF, height: file.little16(28) & 0x3FFF);
  }
  return null;
}
