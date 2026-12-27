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
  final latin = FontLoader('PlusJakartaSans');
  for (final weight in [400, 500, 600, 700, 800]) {
    latin.addFont(read('PlusJakartaSans-$weight.ttf'));
  }
  await latin.load();
  await (FontLoader('NotoSansJP')..addFont(read('NotoSansJP-400.ttf'))).load();
  await testMain();
}
