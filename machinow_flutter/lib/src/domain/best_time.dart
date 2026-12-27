import 'shop_time.dart';

/// When to go, worked out from a restaurant's usual busy hours. The wording is
/// in `text/texts.dart`; this is only the rule, so it is easy to test.
sealed class BestTime {
  const BestTime(this.hour);
  final int hour;
}

/// Busy now, quieter from [hour].
class QuieterFrom extends BestTime {
  const QuieterFrom(super.hour);
}

/// Quiet now, but the rush starts at [hour]: go now.
class GoBefore extends BestTime {
  const GoBefore(super.hour);
}

/// - Busy now: when it gets quieter.
/// - Busy within the next hour: go now.
/// - Otherwise null (nothing useful to say).
BestTime? bestTime(List<int> busyHours, DateTime now) {
  if (busyHours.isEmpty) return null;
  final busy = busyHours.toSet();
  final hour = shopTime(now).hour;
  if (busy.contains(hour)) {
    var next = hour + 1;
    while (busy.contains(next) && next < 24) {
      next++;
    }
    return next >= 24 ? null : QuieterFrom(next);
  }
  if (busy.contains(hour + 1)) return GoBefore(hour + 1);
  return null;
}
