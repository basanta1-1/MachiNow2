import 'package:flutter/foundation.dart';
import 'package:quick_actions/quick_actions.dart';

import '../domain/restaurant.dart';

/// "Seats free / Getting busy / Full" from the app icon: press and hold the
/// MachiNow icon on the home screen and pick one, without opening the shop
/// screen first. Works on iPhone and Android; does nothing on the web.
///
/// Lock-screen buttons (an Android notification with three buttons, an
/// iPhone Live Activity and widget) need native code and come with the
/// store builds; see docs/quick-updates.md.
class StatusShortcuts {
  const StatusShortcuts();

  static const seatsFree = 'status_seats_free';
  static const gettingBusy = 'status_getting_busy';
  static const full = 'status_full';

  /// The status a shortcut sets, or null for an unknown one.
  static QuickLevel? levelFor(String type) => switch (type) {
    seatsFree => QuickLevel.seatsFree,
    gettingBusy => QuickLevel.gettingBusy,
    full => QuickLevel.full,
    _ => null,
  };

  /// False in a browser, which has no app icon to press.
  static bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.android);

  /// Calls [onPicked] with one of the type constants when a shortcut is used.
  void listen(void Function(String type) onPicked) {
    if (!isSupported) return;
    const QuickActions().initialize(onPicked);
  }

  /// Shows the three shortcuts (owners) or removes them (everyone else).
  Future<void> show({
    required bool on,
    required String seatsFreeLabel,
    required String gettingBusyLabel,
    required String fullLabel,
  }) async {
    if (!isSupported) return;
    const actions = QuickActions();
    if (!on) {
      await actions.clearShortcutItems();
      return;
    }
    await actions.setShortcutItems([
      ShortcutItem(type: seatsFree, localizedTitle: seatsFreeLabel),
      ShortcutItem(type: gettingBusy, localizedTitle: gettingBusyLabel),
      ShortcutItem(type: full, localizedTitle: fullLabel),
    ]);
  }
}
