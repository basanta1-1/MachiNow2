import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';
import '../domain/best_time.dart';
import '../domain/cuisines.dart';
import '../domain/restaurant.dart';
import '../domain/shop_post.dart';

export '../../l10n/app_localizations.dart';

/// Every sentence the app shows, in the phone's language (English or
/// Japanese). Translations live in `lib/l10n/app_*.arb`.
extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
  bool get isJapanese => Localizations.localeOf(this).languageCode == 'ja';
}

String statusLabel(AppLocalizations l, LiveStatus status) => switch (status) {
  LiveStatus.seatsFree => l.statusSeatsFree,
  LiveStatus.normal => l.statusNormal,
  LiveStatus.busy => l.statusBusy,
  LiveStatus.full => l.statusFull,
  LiveStatus.closed => l.statusClosed,
  LiveStatus.outdated => l.statusOutdated,
  LiveStatus.noLiveData => l.statusNoLiveData,
};

String levelLabel(AppLocalizations l, QuickLevel level) => switch (level) {
  QuickLevel.seatsFree => l.levelSeatsFree,
  QuickLevel.gettingBusy => l.levelGettingBusy,
  QuickLevel.full => l.levelFull,
};

String formatWait(AppLocalizations l, int minutes) {
  if (minutes <= 0) return l.noWait;
  if (minutes < 60) return l.waitMinutes(minutes);
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  return rest == 0 ? l.waitHours(hours) : l.waitHoursMinutes(hours, rest);
}

String formatAgo(AppLocalizations l, DateTime? time, DateTime now) {
  if (time == null) return l.agoNever;
  final minutes = now.difference(time).inMinutes;
  if (minutes < 1) return l.agoJustNow;
  if (minutes < 60) return l.agoMinutes(minutes);
  final hours = minutes ~/ 60;
  if (hours < 24) return l.agoHours(hours);
  return l.agoDays(hours ~/ 24);
}

/// Short line for list cards, e.g. "16/28 seats taken" or "Getting busy".
String seatsBadge(AppLocalizations l, Restaurant r) {
  if (r.countsSeats) return l.badgeSeatsTakenOf(r.seatsTaken, r.seats);
  return switch (r.level) {
    QuickLevel.seatsFree => l.badgeSeatsAvailable,
    QuickLevel.gettingBusy => l.badgeGettingBusy,
    QuickLevel.full => l.badgeAllTaken,
  };
}

/// Longer sentence for the detail screen.
String seatsSentence(AppLocalizations l, Restaurant r) {
  if (!r.countsSeats) {
    return switch (r.level) {
      QuickLevel.seatsFree => l.sentenceSeatsFree,
      QuickLevel.gettingBusy => l.sentenceGettingBusy,
      QuickLevel.full => l.sentenceFull,
    };
  }
  if (r.seatsOpen == 0) return l.sentenceAllSeatsTaken(r.seats);
  return l.sentenceSeatsOpenOf(r.seatsOpen, r.seats);
}

/// Wait to show customers, or null when they can sit right away.
String? waitText(AppLocalizations l, Restaurant r) {
  if (!r.isOpen || r.canSitNow) return null;
  if (r.waitNotPosted) return l.askAtDoor;
  return l.waitSuffix(formatWait(l, r.waitMinutes));
}

String? bestTimeText(AppLocalizations l, List<int> busyHours, DateTime now) =>
    switch (bestTime(busyHours, now)) {
      QuieterFrom(:final hour) => l.hintQuieterFrom(hour),
      GoBefore(:final hour) => l.hintGoNow(hour),
      null => null,
    };

String priceDescription(AppLocalizations l, int level) => switch (level) {
  1 => l.priceUnder1000,
  2 => l.price1000to2000,
  _ => l.priceOver2000,
};

/// Cuisine tags are stored in English; shown in the phone's language.
String cuisineName(BuildContext context, String tag) =>
    context.isJapanese ? (cuisineNamesJa[tag] ?? tag) : tag;

/// Label on a Feed post, e.g. "Today's special".
String postKindLabel(AppLocalizations l10n, PostKind kind) => switch (kind) {
  PostKind.special => l10n.postKindSpecial,
  PostKind.offer => l10n.postKindOffer,
  PostKind.newDish => l10n.postKindNewDish,
  PostKind.news => l10n.postKindNews,
};
