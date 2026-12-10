import 'formatters.dart';
import 'restaurant.dart';

/// The sentences customers read about a restaurant. Pure Dart so the wording
/// rules are unit tested, and so a Japanese version can be added in one place.

/// Short line for list cards, e.g. "16/28 seats" or "Getting busy".
String seatsBadge(Restaurant r) {
  if (r.countsSeats) return '${r.seatsTaken}/${r.seats} seats taken';
  return switch (r.level) {
    QuickLevel.seatsFree => 'Seats available',
    QuickLevel.gettingBusy => 'Getting busy',
    QuickLevel.full => 'All seats taken',
  };
}

/// Longer sentence for the detail screen.
String seatsSentence(Restaurant r) {
  if (!r.countsSeats) {
    return switch (r.level) {
      QuickLevel.seatsFree => 'Seats available now',
      QuickLevel.gettingBusy => 'Getting busy, you may wait a little',
      QuickLevel.full => 'All seats taken right now',
    };
  }
  if (r.seatsOpen == 0) return 'All ${r.seats} seats taken';
  return '${plural(r.seatsOpen, 'seat')} open of ${r.seats}';
}

/// Wait to show customers, or null when they can sit right away.
String? waitText(Restaurant r) {
  if (!r.isOpen || r.canSitNow) return null;
  if (r.waitNotPosted) return 'Ask at the door';
  return '${formatWait(r.waitMinutes)} wait';
}

/// A short tip about when to go, from the restaurant's usual busy hours.
/// - Busy now: "Usually quieter from 14:00".
/// - Busy within the next hour: "Gets busy at 18:00, go now".
/// - Otherwise null (nothing useful to say).
String? bestTimeHint(List<int> busyHours, DateTime now) {
  if (busyHours.isEmpty) return null;
  final busy = busyHours.toSet();
  final hour = now.hour;
  if (busy.contains(hour)) {
    var next = hour + 1;
    while (busy.contains(next) && next < 24) {
      next++;
    }
    return next >= 24 ? null : 'Usually quieter from $next:00';
  }
  if (busy.contains(hour + 1)) return 'Gets busy at ${hour + 1}:00, go now';
  return null;
}
