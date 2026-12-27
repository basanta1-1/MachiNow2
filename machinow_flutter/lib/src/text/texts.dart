import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../l10n/app_localizations.dart';
import '../domain/best_time.dart';
import '../domain/areas.dart';
import '../domain/cuisines.dart';
import '../domain/formatters.dart';
import '../domain/place_filters.dart';
import '../domain/restaurant.dart';
import '../domain/shop_post.dart';
import '../domain/shop_time.dart';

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

/// The answer to "can I eat there now?", in a few words.
String statusHeadline(BuildContext context, Restaurant r, DateTime now) {
  final l = context.l10n;
  final status = r.statusAt(now);
  switch (status) {
    case LiveStatus.noLiveData:
      return l.headNoLiveSeats;
    case LiveStatus.outdated:
      return l.headNotConfirmed;
    case LiveStatus.closed:
      final next = r.isWithinHours(now) ? null : r.nextOpening(now);
      if (next == null) return l.statusClosed;
      final time = formatClock(next.minutes);
      if (next.daysAhead == 0) return l.headOpensAt(time);
      final day = (shopTime(now).weekday - 1 + next.daysAhead) % 7 + 1;
      return l.headOpensOn(weekdayName(context, day), time);
    case LiveStatus.seatsFree || LiveStatus.normal || LiveStatus.busy || LiveStatus.full:
      if (r.countsSeats && r.canSitNow) return l.headSeatsFree(r.seatsOpen);
      if (r.canSitNow) return levelLabel(l, r.level);
      if (r.waitMinutes case > 0 && < 60) return l.headWaitMinutes(r.waitMinutes);
      if (r.waitMinutes > 0) return l.headWait(formatWait(l, r.waitMinutes));
      if (!r.countsSeats) return levelLabel(l, r.level);
      return status == LiveStatus.full ? l.levelFull : l.levelGettingBusy;
  }
}

/// How sure the status is, or null when there is none to be sure of.
String? confirmedText(AppLocalizations l, Restaurant r, DateTime now) {
  final updated = r.updatedAt;
  switch (r.statusAt(now)) {
    case LiveStatus.closed:
      return null;
    case LiveStatus.noLiveData:
      return l.askBeforeYouGo;
    case LiveStatus.outdated:
      return updated == null ? l.askBeforeYouGo : l.lastUpdate(formatAgo(l, updated, now));
    case LiveStatus.seatsFree || LiveStatus.normal || LiveStatus.busy || LiveStatus.full:
      final ago = formatAgo(l, updated, now);
      return r.isConfirmed(now) ? l.confirmedAgo(ago) : l.mayHaveChanged(ago);
  }
}

/// "5 min walk", or the distance when nobody would walk it.
String shortWalkText(AppLocalizations l, double meters) => switch (sensibleWalkMinutes(meters)) {
  final minutes? => l.walkTime(minutes),
  null => formatDistance(meters),
};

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

/// "Closed right now. Opens at 17:00."
String closedSentence(BuildContext context, Restaurant r, DateTime now) {
  final l = context.l10n;
  // Switched off by the owner during opening hours: nobody knows until when.
  final next = r.isWithinHours(now) ? null : r.nextOpening(now);
  if (next == null) return l.closedNow;
  final time = formatClock(next.minutes);
  return switch (next.daysAhead) {
    0 => l.closedOpensToday(time),
    1 => l.closedOpensTomorrow(time),
    final days => l.closedOpensOn(
      weekdayName(context, (shopTime(now).weekday - 1 + days) % 7 + 1),
      time,
    ),
  };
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

/// How far, how long on foot (only if anyone would walk it) and from where.
String distanceText(AppLocalizations l, double meters, {required bool fromCustomer}) {
  final distance = formatDistance(meters);
  final minutes = sensibleWalkMinutes(meters);
  if (fromCustomer) {
    return minutes == null ? l.distanceFromYou(distance) : l.distanceFromYouWalk(distance, minutes);
  }
  return minutes == null
      ? l.distanceFromShibuya(distance)
      : l.distanceFromShibuyaWalk(distance, minutes);
}

/// The same without the walking time, for tight rows.
String shortDistanceText(AppLocalizations l, double meters, {required bool fromCustomer}) =>
    fromCustomer
    ? l.distanceFromYou(formatDistance(meters))
    : l.distanceFromShibuya(formatDistance(meters));

String areaName(BuildContext context, AreaName area) => context.isJapanese ? area.ja : area.en;

/// Label on a filter chip.
String filterLabel(BuildContext context, PlaceFilter filter) => switch (filter) {
  PlaceFilter.seatsFree => context.l10n.filterSeatsFree,
  PlaceFilter.openNow => context.l10n.filterOpenNow,
  PlaceFilter.saved => context.l10n.navSaved,
  PlaceFilter.under1000 => context.l10n.filterUnder1000,
  PlaceFilter.lateNight => context.l10n.filterLateNight,
  _ => cuisineName(context, filter.tag!),
};

/// Short weekday name, 1 = Monday to 7 = Sunday.
String weekdayName(BuildContext context, int weekday) =>
    DateFormat.E(Localizations.localeOf(context).languageCode)
        .format(DateTime(2024, 1, weekday)); // 1 January 2024 was a Monday.

/// Label on a Feed post, e.g. "Today's special".
String postKindLabel(AppLocalizations l10n, PostKind kind) => switch (kind) {
  PostKind.special => l10n.postKindSpecial,
  PostKind.offer => l10n.postKindOffer,
  PostKind.newDish => l10n.postKindNewDish,
  PostKind.news => l10n.postKindNews,
};
