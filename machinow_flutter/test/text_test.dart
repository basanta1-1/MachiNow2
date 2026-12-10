import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:machinow/src/domain/formatters.dart';
import 'package:machinow/src/domain/restaurant.dart';
import 'package:machinow/src/text/texts.dart';

void main() {
  final now = DateTime(2026, 12, 10, 12);
  final en = lookupAppLocalizations(const Locale('en'));
  final ja = lookupAppLocalizations(const Locale('ja'));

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

  test('formatWait in English and Japanese', () {
    expect(formatWait(en, 0), 'No wait');
    expect(formatWait(en, 20), '~20 min');
    expect(formatWait(en, 60), '~1 h');
    expect(formatWait(en, 75), '~1 h 15 min');
    expect(formatWait(ja, 20), '約20分');
    expect(formatWait(ja, 75), '約1時間15分');
  });

  test('formatAgo', () {
    expect(formatAgo(en, now, now), 'just now');
    expect(
      formatAgo(en, now.subtract(const Duration(minutes: 5)), now),
      '5m ago',
    );
    expect(
      formatAgo(en, now.subtract(const Duration(hours: 3)), now),
      '3h ago',
    );
    expect(formatAgo(en, null, now), 'never');
    expect(formatAgo(ja, now.subtract(const Duration(minutes: 5)), now), '5分前');
  });

  group('customer wording', () {
    const base = Restaurant(
      id: 'r',
      name: 'n',
      area: 'a',
      latitude: 0,
      longitude: 0,
      seats: 10,
    );

    test('no wait line when people can sit right away', () {
      expect(waitText(en, base), isNull);
    });

    test('asks at the door when busy without a posted wait', () {
      expect(waitText(en, base.withLevel(QuickLevel.full)), 'Ask at the door');
    });

    test('shows the posted wait', () {
      final r = base.withLevel(QuickLevel.full).withWaitMinutes(20);
      expect(waitText(en, r), '~20 min wait');
      expect(waitText(ja, r), '待ち約20分');
    });

    test('counted seats sentence, with plurals', () {
      final r = base.copyWith(countsSeats: true, seatsTaken: 9);
      expect(seatsSentence(en, r), '1 seat open of 10');
      expect(
        seatsSentence(en, r.withSeatsTakenChangedBy(-1)),
        '2 seats open of 10',
      );
      expect(
        seatsSentence(en, r.withSeatsTakenChangedBy(1)),
        'All 10 seats taken',
      );
      expect(seatsSentence(ja, r), '10席中 1席空き');
    });
  });

  test('every status has a label in both languages', () {
    for (final status in LiveStatus.values) {
      expect(statusLabel(en, status), isNotEmpty);
      expect(statusLabel(ja, status), isNotEmpty);
    }
    expect(statusLabel(ja, LiveStatus.full), '満席');
  });
}
