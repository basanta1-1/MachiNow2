import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

enum ShareOutcome { shared, copied }

/// Opens the phone's share sheet (LINE, Messenger, Instagram, anything).
///
/// In a browser the share sheet is often missing or blocked inside frames,
/// so the web build copies the text instead and the screen says so.
class ShareService {
  const ShareService();

  Future<ShareOutcome> share(String text) async {
    if (kIsWeb) {
      await Clipboard.setData(ClipboardData(text: text));
      return ShareOutcome.copied;
    }
    await SharePlus.instance.share(ShareParams(text: text));
    return ShareOutcome.shared;
  }
}
