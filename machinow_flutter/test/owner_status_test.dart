import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:machinow/src/data/restaurant_repository.dart';
import 'package:machinow/src/domain/restaurant.dart';
import 'package:machinow/src/features/staff/owner_home.dart';
import 'package:machinow/l10n/app_localizations.dart';
import 'package:machinow/src/services/server_clock.dart';
import 'package:machinow/src/services/status_shortcuts.dart';
import 'package:machinow/src/state/app_state.dart';
import 'package:machinow/src/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

Restaurant myShop({
  Duration age = Duration.zero,
  bool isOpen = true,
  QuickLevel level = QuickLevel.seatsFree,
}) => Restaurant(
  id: 'mine',
  name: 'My Momo',
  area: 'Ebisu',
  cuisines: const ['Momo'],
  latitude: 35.65,
  longitude: 139.71,
  seats: 12,
  isOpen: isOpen,
  level: level,
  updatedAt: testNow.subtract(age),
  review: ReviewStatus.approved,
);

/// A server whose list arrives when the test says so.
class SlowServer implements RestaurantRepository {
  final _lists = StreamController<List<Restaurant>>.broadcast();
  final saved = <Restaurant>[];
  final confirmed = <DateTime>[];

  /// What the server has, when this phone hasn't heard it yet.
  Restaurant? newer;

  Restaurant? _last;

  void answer(Restaurant shop) => _lists.add([_last = shop]);

  @override
  Stream<List<Restaurant>> watchAll() => _lists.stream;

  @override
  Future<void> update(Restaurant before, Restaurant after, {Set<String> always = const {}}) async {
    saved.add(after);
    answer(after);
  }

  @override
  Future<void> confirm(Restaurant seen, DateTime at) async {
    if (!(newer ?? seen).hasSameStatusAs(seen)) throw const StatusChangedException();
    confirmed.add(at);
    answer(seen.touched(at));
  }

  @override
  Future<Restaurant?> latest(String id) async => newer ?? _last;

  @override
  void dispose() => _lists.close();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// App-icon shortcuts, pressed by the test.
class FakeShortcuts extends StatusShortcuts {
  late void Function(String type) pick;

  @override
  void listen(void Function(String type) onPicked) => pick = onPicked;
}

void main() {
  late SlowServer server;
  late FakeShortcuts shortcuts;
  late AppState state;

  Future<void> open(WidgetTester tester, [Restaurant? shop]) async {
    tester.view.physicalSize = const Size(390, 3000) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    server = SlowServer();
    shortcuts = FakeShortcuts();
    state = (await tester.runAsync(
      () => makeState(
        prefs: {'role': 'owner', 'account_provider': 'Google', 'my_restaurant_id': 'mine'},
        repository: server,
      ),
    ))!;
    addTearDown(state.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(Brightness.light),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: OwnerHome(state: state, shortcuts: shortcuts),
      ),
    );
    await tester.pump();
    if (shop == null) return;
    server.answer(shop);
    await tester.pumpAndSettle();
  }

  group('still the same', () {
    testWidgets('makes an old status count again without changing it', (tester) async {
      await open(tester, myShop(age: const Duration(minutes: 100), level: QuickLevel.full));
      expect(find.textContaining('no longer see this as confirmed'), findsOne);

      await tester.tap(find.text('Still the same'));
      await tester.pumpAndSettle();

      expect(server.confirmed, [testNow]);
      expect(server.saved, isEmpty);
      expect(state.myRestaurant!.level, QuickLevel.full);
      expect(find.textContaining('no longer see this as confirmed'), findsNothing);
      expect(find.text('Confirm again by 22:00, or customers see it as not confirmed.'), findsOne);
    });

    testWidgets('tapping the current status confirms it and adds nothing to undo', (tester) async {
      await open(tester, myShop(age: const Duration(minutes: 40), level: QuickLevel.full));
      await tester.tap(find.text('Full').last);
      await tester.pumpAndSettle();
      expect(server.saved.single.updatedAt, testNow);
      expect(state.canUndo, isFalse);
    });

    testWidgets('leaves no older tap to undo', (tester) async {
      await open(tester, myShop());
      await tester.tap(find.text('Full'));
      await tester.pumpAndSettle();
      expect(state.canUndo, isTrue);
      await tester.tap(find.text('Still the same'));
      await tester.pumpAndSettle();
      expect(state.canUndo, isFalse);
    });

    testWidgets('says so when another phone changed the status', (tester) async {
      await open(tester, myShop());
      server.newer = myShop(level: QuickLevel.full);
      await tester.tap(find.text('Still the same'));
      await tester.pumpAndSettle();
      expect(server.confirmed, isEmpty);
      expect(find.textContaining('changed on another phone'), findsOne);
    });

    test('does not tell followers again that a quiet shop has free seats', () {
      final old = myShop(age: const Duration(minutes: 100));
      expect(becameSeatsFree(old, old.touched(testNow), testNow), isFalse);
      final wasFull = myShop(age: const Duration(minutes: 100), level: QuickLevel.full);
      expect(becameSeatsFree(wasFull, myShop(), testNow), isTrue);
    });

    testWidgets('is not offered while closed; opening the shop is', (tester) async {
      await open(tester, myShop(isOpen: false));
      expect(find.text('Still the same'), findsNothing);
      await tester.tap(find.text('Open the shop'));
      await tester.pumpAndSettle();
      expect(server.saved.single.isOpen, isTrue);
      expect(find.text('Still the same'), findsOne);
    });
  });

  group('app-icon shortcut', () {
    testWidgets('that started the app waits for the shop, then saves once', (tester) async {
      await open(tester);
      shortcuts.pick(StatusShortcuts.full);
      await tester.pump();
      expect(server.saved, isEmpty);

      server.answer(myShop());
      await tester.pumpAndSettle();

      expect(server.saved.single.level, QuickLevel.full);
      expect(find.text('Saved as "Full".'), findsOne);
    });

    testWidgets('says so when the shop is closed, and changes nothing', (tester) async {
      await open(tester, myShop(isOpen: false));
      shortcuts.pick(StatusShortcuts.full);
      await tester.pumpAndSettle();
      expect(server.saved, isEmpty);
      expect(find.textContaining('Your shop is set to Closed'), findsOne);
    });
  });

  testWidgets('a shortcut asks the server whether the shop is open', (tester) async {
    await open(tester, myShop(isOpen: false));
    server.newer = myShop();
    shortcuts.pick(StatusShortcuts.full);
    await tester.pumpAndSettle();
    expect(server.saved.single.level, QuickLevel.full);
    expect(server.saved.single.isOpen, isTrue);
  });

  testWidgets('the owner screen fits a small phone with large text', (tester) async {
    await open(tester, myShop(age: const Duration(minutes: 100)));
    tester.view.physicalSize = const Size(320, 3600) * 3;
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  group('server clock', () {
    var phone = testNow;
    var passed = Duration.zero;
    setUp(() {
      phone = testNow;
      passed = Duration.zero;
    });

    test('corrects a phone that is an hour fast', () async {
      final real = testNow.subtract(const Duration(hours: 1));
      final clock = ServerClock(() async => real, phone: () => phone);
      expect(clock.now(), testNow);
      await clock.sync();
      expect(clock.now(), real);
    });

    test('leaves a phone alone that is right to a few seconds', () async {
      final clock = ServerClock(
        () async => testNow.subtract(const Duration(seconds: 3)),
        phone: () => phone,
      );
      await clock.sync();
      expect(clock.now(), testNow);
    });

    test('keeps what it knew when the server does not answer', () async {
      DateTime? answer = testNow.add(const Duration(hours: 2));
      final clock = ServerClock(
        () async => answer ?? (throw Exception('offline')),
        phone: () => phone,
      );
      await clock.sync();
      answer = null;
      await clock.sync();
      expect(clock.now(), testNow.add(const Duration(hours: 2)));
    });

    test('notices that someone set the phone right', () async {
      final real = testNow.subtract(const Duration(hours: 1));
      var asked = 0;
      final clock = ServerClock(
        () async {
          asked++;
          return real;
        },
        phone: () => phone,
        elapsed: () => passed,
      );
      await clock.syncIfNeeded();
      await clock.syncIfNeeded();
      expect(asked, 1);
      phone = real;
      await clock.syncIfNeeded();
      expect(clock.now(), real);
    });

    test('tries again until the server answers', () async {
      DateTime? answer;
      final clock = ServerClock(() async => answer, phone: () => phone, elapsed: () => passed);
      await clock.syncIfNeeded();
      expect(clock.now(), phone);
      answer = testNow.subtract(const Duration(hours: 1));
      await clock.syncIfNeeded();
      expect(clock.now(), answer);
    });

    test('ignores an answer that took too long', () async {
      final clock = ServerClock(() async {
        phone = phone.add(const Duration(minutes: 5));
        return testNow;
      }, phone: () => phone);
      await clock.sync();
      expect(clock.now(), phone);
    });
  });
}
