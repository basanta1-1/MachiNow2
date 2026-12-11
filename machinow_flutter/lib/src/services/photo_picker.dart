import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

/// Picks a cover photo and shrinks it so it stays light to store and load.
class PhotoPicker {
  const PhotoPicker();

  static const maxSide = 1000.0;
  static const quality = 70;

  /// The photo's bytes, or null if the user cancelled.
  Future<Uint8List?> pick() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: maxSide,
      maxHeight: maxSide,
      imageQuality: quality,
    );
    return file?.readAsBytes();
  }
}
