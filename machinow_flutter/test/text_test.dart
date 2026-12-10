import 'package:flutter_test/flutter_test.dart';
import 'package:machinow/src/domain/customer_text.dart';
import 'package:machinow/src/domain/formatters.dart';
import 'package:machinow/src/domain/restaurant.dart';

void main() {
  final now = DateTime(2026, 12, 10, 12);

  test('formatHours joins neighbouring hours', () {
    expect(formatHours([18, 12, 13, 19, 20]), '12:00–14:00, 18:00–21:00');
    expect(formatHours([]), '');
    expect(formatHours([23]), '23:00–24:00');
    expect(formatHours([12, 12, 13]), '12:00–14:00');
  });

  test('formatDistance and walkMinutes', () {
    expect(formatDistance(234), '230 m');
    expect(formatDistance(1530), '1.5 km');
    expect(formatDistance(996), '1.0 km');
    expect(walkMinutes(0), 1);
    expect(walkMinutes(800), 13);
  });

  test('formatWait', () {
    expect(formatWait(0), 'No wait');
    expect(formatWait(20), '~20 min');
    expect(formatWait(60), '~1 h');
    expect(formatWait(75), '~1 h 15 min');
  });

  test('formatAgo', () {
    expect(formatAgo(now, now), 'just now');
    expect(formatAgo(now.subtract(const Duration(minutes: 5)), now), '5m ago');
    expect(formatAgo(now.subtract(const Duration(hours: 3)), now), '3h ago');
    expect(formatAgo(null, now), 'never');
  });

  group('customer wording', () {
    const base = Restaurant(id: 'r', name: 'n', area: 'a', latitude: 0, longitude: 0, seats: 10);

    test('no wait line when people can sit right away', () {
      expect(waitText(base), isNull);
    });

    test('asks at the door when busy without a posted wait', () {
      expect(waitText(base.withLevel(QuickLevel.full)), 'Ask at the door');
    });

    test('shows the posted wait', () {
      expect(waitText(base.withLevel(QuickLevel.full).withWaitMinutes(20)), '~20 min wait');
    });

    test('counted seats sentence', () {
      final r = base.copyWith(countsSeats: true, seatsTaken: 9);
      expect(seatsSentence(r), '1 seat open of 10');
      expect(seatsSentence(r.withSeatsTakenChangedBy(1)), 'All 10 seats taken');
    });
  });
}
