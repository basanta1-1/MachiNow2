import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tests lay out text with the app's own fonts. The stand-in font of the
/// test runner is about twice as wide, which hides or invents overflows.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  Future<ByteData> read(String file) async =>
      ByteData.sublistView(await File('assets/fonts/$file').readAsBytes());
  Future<void> load(String family, List<String> files) {
    final font = FontLoader(family);
    for (final file in files) {
      font.addFont(read(file));
    }
    return font.load();
  }

  await load('ZenKaku', ['ZenKaku-400.ttf', 'ZenKaku-500.ttf', 'ZenKaku-700.ttf']);
  await load('ZenKakuJP', ['ZenKakuJP-500.ttf', 'ZenKakuJP-700.ttf']);
  await load('PlusJakartaSans', ['PlusJakartaSans-600.ttf']);
  await testMain();
}
