import 'package:flutter_test/flutter_test.dart';
import 'package:machinow/src/domain/restaurant.dart';

final now = DateTime(2026, 12, 10, 12);

Restaurant make({
  bool countsSeats = false,
  int seats = 10,
  int taken = 0,
  int waiting = 0,
  QuickLevel level = QuickLevel.seatsFree,
  int waitMinutes = 0,
  DateTime? updatedAt,
  bool isOpen = true,
  bool hasJoined = true,
}) => Restaurant(
  id: 'r1',
  name: 'Test Curry',
  area: 'Shibuya',
  cuisines: const ['Indian', 'Curry'],
  latitude: 35.0,
  longitude: 139.0,
  countsSeats: countsSeats,
  seats: seats,
  seatsTaken: taken,
  peopleWaiting: waiting,
  level: level,
  waitMinutes: waitMinutes,
  updatedAt: updatedAt ?? now,
  isOpen: isOpen,
  hasJoined: hasJoined,
);

void main() {
  group('status', () {
    test('quick mode follows the button staff tapped', () {
      expect(make(level: QuickLevel.seatsFree).statusAt(now), LiveStatus.seatsFree);
      expect(make(level: QuickLevel.gettingBusy).statusAt(now), LiveStatus.busy);
      expect(make(level: QuickLevel.full).statusAt(now), LiveStatus.full);
    });

    test('count mode uses seat thresholds and people waiting', () {
      expect(make(countsSeats: true, taken: 3).statusAt(now), LiveStatus.seatsFree);
      expect(make(countsSeats: true, taken: 4).statusAt(now), LiveStatus.normal);
      expect(make(countsSeats: true, taken: 8).statusAt(now), LiveStatus.busy);
      expect(make(countsSeats: true, taken: 2, waiting: 1).statusAt(now), LiveStatus.busy);
      expect(make(countsSeats: true, taken: 10).statusAt(now), LiveStatus.full);
    });

    test('closed and not-joined win over everything', () {
      expect(make(level: QuickLevel.full, isOpen: false).statusAt(now), LiveStatus.closed);
      expect(make(hasJoined: false).statusAt(now), LiveStatus.noLiveData);
    });

    test('an old update is shown as outdated instead of a stale "Full"', () {
      final old = make(
        level: QuickLevel.full,
        updatedAt: now.subtract(const Duration(minutes: 91)),
      );
      expect(old.statusAt(now), LiveStatus.outdated);
      final recent = make(
        level: QuickLevel.full,
        updatedAt: now.subtract(const Duration(minutes: 89)),
      );
      expect(recent.statusAt(now), LiveStatus.full);
    });

    test('a status from the future comes from a wrong clock and is not trusted', () {
      Restaurant ahead(int minutes) => make(
        level: QuickLevel.seatsFree,
        updatedAt: now.add(Duration(minutes: minutes)),
      );
      expect(ahead(60).statusAt(now), LiveStatus.outdated);
      expect(ahead(60).isConfirmed(now), isFalse);
      expect(ahead(2).isConfirmed(now), isTrue);
    });

    test('a restaurant that never posted is outdated', () {
      const never = Restaurant(id: 'x', name: 'n', area: 'a', latitude: 0, longitude: 0);
      expect(never.statusAt(now), LiveStatus.outdated);
    });
  });

  group('staff actions', () {
    test('going back to seats free clears the wait time', () {
      final r = make(level: QuickLevel.full, waitMinutes: 30).withLevel(QuickLevel.seatsFree);
      expect(r.waitMinutes, 0);
    });

    test('seat counter stays between 0 and the number of seats', () {
      expect(make(taken: 0).withSeatsTakenChangedBy(-1).seatsTaken, 0);
      expect(make(taken: 10).withSeatsTakenChangedBy(1).seatsTaken, 10);
      expect(make(waiting: 0).withPeopleWaitingChangedBy(-1).peopleWaiting, 0);
    });

    test('changes return a new copy and leave the original alone', () {
      final original = make(taken: 2);
      final changed = original.withSeatsTakenChangedBy(1);
      expect(original.seatsTaken, 2);
      expect(changed.seatsTaken, 3);
    });

    test('an old wait time is cleared once seats free up in count mode', () {
      final rush = make(countsSeats: true, taken: 10, waitMinutes: 45);
      final calm = rush.withSeatsTakenChangedBy(-3);
      expect(calm.waitMinutes, 0);
      expect(calm.withPeopleWaitingChangedBy(1).waitMinutes, 0);
    });

    test('closing clears the day', () {
      final r = make(countsSeats: true, taken: 7, waiting: 3, waitMinutes: 20).closed();
      expect([r.isOpen, r.seatsTaken, r.peopleWaiting, r.waitMinutes], [false, 0, 0, 0]);
    });
  });

  group('switching count mode keeps what customers see', () {
    for (final level in QuickLevel.values) {
      test('turning counts on from $level', () {
        final before = make(level: level, taken: 0);
        final after = before.withCountMode(true);
        expect(after.countsSeats, isTrue);
        if (level != QuickLevel.gettingBusy) expect(after.canSitNow, before.canSitNow);
        if (level == QuickLevel.full) expect(after.statusAt(now), LiveStatus.full);
        if (level == QuickLevel.gettingBusy) expect(after.statusAt(now), LiveStatus.busy);
      });
    }

    test('getting busy never jumps to Full in a small restaurant', () {
      final r = make(seats: 4, level: QuickLevel.gettingBusy).withCountMode(true);
      expect(r.statusAt(now), isNot(LiveStatus.full));
    });

    test('a restaurant without seats keeps quick mode', () {
      final r = make(seats: 0, level: QuickLevel.full);
      expect(r.withCountMode(true), same(r));
    });

    test('turning counts off from a full room taps Full', () {
      final r = make(countsSeats: true, taken: 10).withCountMode(false);
      expect(r.level, QuickLevel.full);
      expect(r.statusAt(now), LiveStatus.full);
    });

    test('turning counts off from a quiet room taps Seats free', () {
      final r = make(countsSeats: true, taken: 1).withCountMode(false);
      expect(r.level, QuickLevel.seatsFree);
    });
  });

  group('search', () {
    test('every word must match name, cuisine or area', () {
      final r = make();
      expect(r.matchesSearch('curry shibuya'), isTrue);
      expect(r.matchesSearch('momo'), isFalse);
      expect(r.matchesSearch('Curry restaurant near me'), isTrue);
      expect(r.matchesSearch('   '), isTrue);
    });
  });

  group('distance', () {
    test('Shibuya to Shinjuku is about 3.6 km', () {
      final shinjuku = make().copyWith(latitude: 35.6896, longitude: 139.7006);
      final meters = shinjuku.distanceMetersFrom(35.6580, 139.7016);
      expect(meters, closeTo(3510, 100));
    });
  });

  group('JSON', () {
    test('round trips', () {
      final r = make(
        countsSeats: true,
        taken: 4,
        waiting: 2,
        waitMinutes: 15,
      ).copyWith(busyHours: [12, 18]);
      final back = Restaurant.fromJson(r.toJson());
      expect(back.toJson(), r.toJson());
    });

    test('bad values are clamped instead of crashing', () {
      final r = Restaurant.fromJson({
        'id': 'x',
        'name': 'A' * 500,
        'seats': 99999,
        'seatsTaken': -5,
        'level': 'NOT_A_LEVEL',
        'busyHours': [12, 99, 'x'],
        'lat': double.nan,
      });
      expect(r.name.length, Restaurant.maxNameLength);
      expect(r.seats, Restaurant.maxSeats);
      expect(r.seatsTaken, 0);
      expect(r.level, QuickLevel.seatsFree);
      expect(r.busyHours, [12]);
      expect(r.latitude, 0);
    });

    test('wrong types never throw', () {
      final r = Restaurant.fromJson({
        'id': 'x',
        'cuisines': 'Curry',
        'busyHours': 12,
        'seats': double.infinity,
        'waitMinutes': double.nan,
      });
      expect(r.cuisines, isEmpty);
      expect(r.busyHours, isEmpty);
      expect(r.seats, 0);
      expect(r.waitMinutes, 0);
    });

    test('an entry without an id is rejected', () {
      expect(() => Restaurant.fromJson({'name': 'x'}), throwsFormatException);
    });
  });
}
