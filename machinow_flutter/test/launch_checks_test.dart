import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:machinow/src/app.dart';
import 'package:machinow/src/data/report_store.dart';
import 'package:machinow/src/data/restaurant_repository.dart';
import 'package:machinow/src/data/support_store.dart';
import 'package:machinow/src/domain/restaurant.dart';
import 'package:machinow/src/features/admin/admin_review_screen.dart';
import 'package:machinow/src/features/admin/reported_shop_screen.dart';
import 'package:machinow/src/features/customer/best_place_card.dart';
import 'package:machinow/src/features/customer/restaurant_detail_screen.dart';
import 'package:machinow/src/features/help/help_screen.dart';
import 'package:machinow/src/features/settings/settings_view.dart';
import 'package:machinow/src/features/staff/setup_screen.dart';
import 'package:machinow/src/features/welcome/auth_screen.dart';
import 'package:machinow/src/services/account_service.dart';
import 'package:machinow/src/services/location_service.dart';
import 'package:machinow/src/state/app_state.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';
import 'live_backend_test.dart' show FakeAccount;

Restaurant place(
  String id, {
  QuickLevel level = QuickLevel.seatsFree,
  Duration age = const Duration(minutes: 2),
  double north = 0,
  List<int> openHours = const [],
  bool isDemo = false,
  ReviewStatus review = ReviewStatus.approved,
}) => Restaurant(
  id: id,
  name: 'Shop $id',
  area: 'Shibuya',
  cuisines: const ['Momo'],
  latitude: shibuyaStation.latitude + north,
  longitude: shibuyaStation.longitude,
  seats: 12,
  phone: '03-1234-5678',
  level: level,
  openHours: openHours,
  isDemo: isDemo,
  updatedAt: testNow.subtract(age),
  review: review,
);

/// The server's list, sent (or failing) when the test says so.
class FakeServer implements RestaurantRepository {
  FakeServer([this.shops]);

  List<Restaurant>? shops;
  final _lists = StreamController<List<Restaurant>>.broadcast();

  void send(List<Restaurant> list) => _lists.add(shops = list);
  void fail() => _lists.addError(const NoConnectionException());

  @override
  Stream<List<Restaurant>> watchAll() async* {
    if (shops case final list?) yield list;
    yield* _lists.stream;
  }

  @override
  void dispose() => _lists.close();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<AppState> show(
  WidgetTester tester, {
  FakeServer? server,
  AccountService? account,
  LocationService location = const FakeLocation(),
  Map<String, Object> prefs = const {},
  Size size = const Size(390, 3000),
  Future<void> Function(AppState state)? before,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final state = (await tester.runAsync(() async {
    final state = await makeState(
      prefs: {'role': 'customer', ...prefs},
      repository: server,
      account: account,
      location: location,
    );
    await before?.call(state);
    await pumpEventQueue();
    return state;
  }))!;
  addTearDown(state.dispose);
  await tester.pumpWidget(MachiNowApp(state: state));
  // Not pumpAndSettle: a loading spinner never settles.
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  return state;
}

/// Lets what the server sent reach the screen.
Future<void> arrive(WidgetTester tester) async {
  await tester.runAsync(pumpEventQueue);
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

Future<void> push(WidgetTester tester, Widget page) async {
  unawaited(
    Navigator.of(tester.element(find.byType(Scaffold).first))
        .push(MaterialPageRoute<void>(builder: (_) => page)),
  );
  await tester.pumpAndSettle();
}

String? bestPlace(WidgetTester tester) =>
    tester.widgetList<BestPlaceCard>(find.byType(BestPlaceCard)).firstOrNull?.restaurant.id;

void main() {
  group('seats-free alert', () {
    testWidgets('appears, and goes away by itself', (tester) async {
      final server = FakeServer([place('a', level: QuickLevel.full)]);
      await show(tester, server: server, before: (s) => s.setNotify('a', on: true));
      server.send([place('a')]);
      await arrive(tester);
      expect(find.byType(SnackBar), findsOne);
      await tester.pump(const Duration(seconds: 9));
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);
    });

    test('needs a status that is confirmed right now', () {
      final full = place('a', level: QuickLevel.full, age: const Duration(minutes: 85));
      expect(becameSeatsFree(full, place('a', age: const Duration(minutes: 80)), testNow), isFalse);
      expect(becameSeatsFree(full, place('a'), testNow), isTrue);
      // 21:30 now, closed since 21:00.
      expect(becameSeatsFree(full, place('a', openHours: [660, 1260]), testNow), isFalse);
    });
  });

  group('best place', () {
    testWidgets('is the nearest one, not the first one', (tester) async {
      await show(
        tester,
        server: FakeServer([place('far', north: 0.02), place('near', north: 0.005)]),
      );
      expect(bestPlace(tester), 'near');
    });

    testWidgets('is one you can still reach and eat at', (tester) async {
      // Closes at 21:45; it is 21:30.
      final closing = place('closing', openHours: [660, 1305]);
      final later = place('later', north: 0.01, openHours: [1020, 1500]);
      await show(tester, server: FakeServer([closing, later]));
      expect(bestPlace(tester), 'later');
    });

    testWidgets('may be anywhere while the location is unknown', (tester) async {
      await show(
        tester,
        server: FakeServer([place('a', north: 0.4)]),
        location: const FakeLocation((point: null, problem: LocationProblem.denied)),
      );
      expect(bestPlace(tester), 'a');
    });

    testWidgets('is not in another city', (tester) async {
      await show(tester, server: FakeServer([place('a', north: 0.4)]));
      expect(bestPlace(tester), isNull);
      expect(find.textContaining('Shop a'), findsOne);
    });
  });

  test('openFor counts to closing time, also past midnight', () {
    expect(place('a', openHours: [1020, 1500]).openFor(testNow), const Duration(minutes: 210));
    final afterMidnight = testNow.add(const Duration(hours: 3));
    expect(place('a', openHours: [1020, 1500]).openFor(afterMidnight), const Duration(minutes: 30));
    expect(place('a').openFor(testNow), isNull);
  });

  group('a made-up shop in the live app', () {
    testWidgets('is never counted, recommended or alerted', (tester) async {
      final server = FakeServer([place('demo', isDemo: true, level: QuickLevel.full)]);
      final state = await show(
        tester,
        server: server,
        account: FakeAccount(),
        before: (s) => s.setNotify('demo', on: true),
      );
      server.send([place('demo', isDemo: true)]);
      await arrive(tester);
      expect(state.seatsFreeCount, 0);
      expect(bestPlace(tester), isNull);
      expect(find.byType(SnackBar), findsNothing);
    });
  });

  group('without a connection', () {
    testWidgets('customers are not told that there are no restaurants', (tester) async {
      final server = FakeServer();
      final state = await show(tester, server: server);
      expect(find.byType(CircularProgressIndicator), findsOne);
      server.fail();
      await tester.pumpAndSettle();
      expect(find.text("Can't reach MachiNow"), findsOne);
      expect(find.text('No restaurants yet'), findsNothing);

      server.send([place('a')]);
      await tester.pumpAndSettle();
      expect(state.cannotConnect, isFalse);
      expect(find.text("Can't reach MachiNow"), findsNothing);
      expect(bestPlace(tester), 'a');
    });

    testWidgets('saved and today say so too', (tester) async {
      final server = FakeServer();
      final state = await show(tester, server: server, before: (s) => s.setSaved('a', on: true));
      server.fail();
      for (final tab in [AppTab.feed, AppTab.saved]) {
        state.selectTab(tab);
        await tester.pumpAndSettle();
        expect(find.text("Can't reach MachiNow"), findsOne, reason: '$tab');
      }
    });

    testWidgets('signing in waits for the shop instead of offering a new one', (tester) async {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/quick_actions'),
        (_) async => null,
      );
      final server = FakeServer([place('a')]);
      final account = FakeAccount();
      final state = await show(tester, server: server, account: account, prefs: {'role': 'owner'});
      expect(state.hasLoaded, isTrue);
      await account.signInWithGoogle();
      await arrive(tester);
      expect(find.text('Set up your restaurant'), findsNothing);
      expect(state.hasLoaded, isFalse);
      server.send([place('a'), place('owner-uid')]);
      await arrive(tester);
      expect(state.myRestaurant?.name, 'Shop owner-uid');
      expect(state.hasLoaded, isTrue);
    });

    testWidgets('an owner is not asked to sign up again', (tester) async {
      final server = FakeServer();
      await show(tester, server: server, prefs: {'role': 'owner', 'account_provider': 'Google'});
      server.fail();
      await tester.pumpAndSettle();
      expect(find.text("Can't reach MachiNow"), findsOne);
      expect(find.text('Set up your restaurant'), findsNothing);
    });
  });

  group('team tools', () {
    Future<AppState> review(WidgetTester tester) async {
      final state = await show(
        tester,
        before: (s) => s.saveMyRestaurant(place('mine', review: ReviewStatus.pending)),
      );
      await push(tester, AdminReviewScreen(state: state));
      return state;
    }

    ReviewStatus? reviewOf(AppState state, String id) => state.restaurantById(id)?.review;

    testWidgets('Approve approves', (tester) async {
      final state = await review(tester);
      await tester.tap(find.text('Approve').last);
      await tester.pumpAndSettle();
      expect(reviewOf(state, 'mine'), ReviewStatus.approved);
    });

    testWidgets('Reject rejects', (tester) async {
      final state = await review(tester);
      await tester.tap(find.text('Reject').last);
      await tester.pumpAndSettle();
      expect(reviewOf(state, 'mine'), ReviewStatus.rejected);

      // Still there, to take it back.
      expect(find.text('Not shown to customers'), findsOne);
      expect(find.text('Reject'), findsNWidgets(state.pendingShops.length));
      await tester.tap(find.text('Approve').last);
      await tester.pumpAndSettle();
      expect(reviewOf(state, 'mine'), ReviewStatus.approved);
    });

    testWidgets('a help message can be deleted, after asking', (tester) async {
      final state = await show(
        tester,
        before: (s) => s.sendSupport(SupportTopic.other, 'The map is wrong'),
      );
      await push(tester, SupportInboxScreen(state: state));
      Future<void> answer(String word) async {
        await tester.tap(find.byTooltip('Delete message'));
        await tester.pumpAndSettle();
        await tester.tap(find.text(word));
        await tester.pumpAndSettle();
      }

      await answer('Cancel');
      expect(state.supportInbox, hasLength(1));
      await answer('Delete');
      expect(state.supportInbox, isEmpty);
    });

    Future<AppState> reported(WidgetTester tester) async {
      final state = await show(
        tester,
        before: (s) => s.reportRestaurant('sample-1', ReportReason.fake),
      );
      await push(tester, ReportedShopScreen(state: state, shopId: 'sample-1'));
      return state;
    }

    testWidgets('Hide asks first, then hides without deleting', (tester) async {
      final state = await reported(tester);
      await tester.tap(find.byIcon(Icons.visibility_off_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(reviewOf(state, 'sample-1'), ReviewStatus.approved);

      await tester.tap(find.byIcon(Icons.visibility_off_rounded));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(of: find.byType(AlertDialog), matching: find.byType(FilledButton)),
      );
      await tester.pumpAndSettle();
      expect(reviewOf(state, 'sample-1'), ReviewStatus.rejected);
    });

    testWidgets('Delete asks first, then deletes', (tester) async {
      final state = await reported(tester);
      await tester.tap(find.byIcon(Icons.delete_forever_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(state.restaurantById('sample-1'), isNotNull);

      await tester.tap(find.byIcon(Icons.delete_forever_rounded));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(of: find.byType(AlertDialog), matching: find.byType(FilledButton)),
      );
      await tester.pumpAndSettle();
      expect(state.restaurantById('sample-1'), isNull);
      expect(state.shopReports, isEmpty);
    });

    testWidgets('Dismiss clears the reports and leaves the shop', (tester) async {
      final state = await reported(tester);
      await tester.tap(find.byIcon(Icons.done_all_rounded));
      await tester.pumpAndSettle();
      expect(state.shopReports, isEmpty);
      expect(reviewOf(state, 'sample-1'), ReviewStatus.approved);
    });
  });

  group('setup form', () {
    final complete = place('mine').copyWith(
      openHours: const [660, 900, 1020, 1320],
      closedDays: const [DateTime.monday],
      busyHours: const [12],
    );

    Future<AppState> openSetup(WidgetTester tester) async {
      final state = await show(
        tester,
        size: const Size(390, 844),
        before: (s) async {
          await s.saveMyRestaurant(complete);
          for (final kind in CheckPhoto.values) {
            await s.setCheckPhoto('mine', kind, (await const FakePicker().pick())!);
          }
        },
      );
      await push(tester, SetupScreen(state: state, existing: complete));
      return state;
    }

    Future<void> save(WidgetTester tester) async {
      final button = find.text('Save changes');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
    }

    for (final (label, message) in [
      ('Restaurant name', 'Enter your restaurant'),
      ('Area', 'Enter the area'),
      ('Number of seats', 'Enter a number'),
      ('Shop phone number', 'Enter a phone number'),
    ]) {
      testWidgets('an empty "$label" is refused from the end of the form', (tester) async {
        final state = await openSetup(tester);
        final field = find.widgetWithText(TextFormField, label);
        await tester.ensureVisible(field);
        await tester.enterText(field, '');
        await save(tester);
        expect(tester.takeException(), isNull);
        expect(find.byType(SetupScreen), findsOne, reason: 'nothing was saved');
        expect(state.restaurantById('mine')!.name, 'Shop mine');
        // The field is back on screen, with its message.
        expect(tester.getRect(field).top, inInclusiveRange(0, 844));
        expect(find.descendant(of: field, matching: find.textContaining(message)), findsWidgets);
      });
    }

    testWidgets('keeps the opening hours and closed days', (tester) async {
      final state = await openSetup(tester);
      await save(tester);
      expect(find.byType(SetupScreen), findsNothing);
      final saved = state.restaurantById('mine')!;
      expect(saved.openHours, complete.openHours);
      expect(saved.closedDays, complete.closedDays);
      expect(saved.busyHours, complete.busyHours);
    });

    testWidgets('saves a closed day that was added', (tester) async {
      final state = await openSetup(tester);
      final tuesday = find.widgetWithText(FilterChip, 'Tue');
      await tester.ensureVisible(tuesday);
      await tester.pumpAndSettle();
      await tester.tap(tuesday);
      await save(tester);
      expect(state.restaurantById('mine')!.closedDays, [DateTime.monday, DateTime.tuesday]);
    });
  });

  group('delete account', () {
    Future<(AppState, FakeAccount)> openDialog(WidgetTester tester) async {
      final account = FakeAccount(uid: 'owner-uid')
        ..provider = 'email'
        ..email = 'owner@example.com';
      final state = await show(tester, server: FakeServer([place('a')]), account: account);
      await push(tester, Scaffold(body: SettingsView(state: state)));
      await tester.ensureVisible(find.text('Delete account'));
      await tester.tap(find.text('Delete account'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'secret12');
      return (state, account);
    }

    testWidgets('Cancel deletes nothing', (tester) async {
      final (_, account) = await openDialog(tester);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(account.deleted, isFalse);
    });

    testWidgets('Delete sends the password', (tester) async {
      final (_, account) = await openDialog(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(account.passwordUsed, 'secret12');
      expect(account.deleted, isTrue);
    });

    testWidgets('a wrong password is said, and nothing is deleted', (tester) async {
      final (_, account) = await openDialog(tester);
      account.failWith = SignInProblem.wrongPassword;
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();
      expect(account.deleted, isFalse);
      expect(find.byType(SnackBar), findsOne);
    });
  });

  group('every screen', () {
    final screens = <String, Widget Function(AppState)?>{
      'nearby': null,
      'today': null,
      'saved': null,
      'shop': (s) => RestaurantDetailScreen(state: s, restaurantId: 'mine'),
      'settings': (s) => Scaffold(body: SettingsView(state: s)),
      'sign-up': (s) => AuthScreen(state: s, role: UserRole.owner, startWithSignUp: true),
      'owner': null,
      'setup': (s) => SetupScreen(state: s, existing: s.restaurantById('mine')),
      'help': (s) => HelpScreen(state: s),
      'report a problem': (s) => ReportProblemScreen(state: s),
      'review': (s) => AdminReviewScreen(state: s),
      'inbox': (s) => SupportInboxScreen(state: s),
      'reported shop': (s) => ReportedShopScreen(state: s, shopId: 'sample-1'),
    };

    Future<void> open(
      WidgetTester tester,
      String name, {
      Size size = const Size(390, 2600),
      String language = 'en',
    }) async {
      final state = await show(
        tester,
        size: size,
        prefs: {
          if (name == 'owner') ...{'role': 'owner', 'account_provider': 'Google'},
          'language_code': language,
        },
        before: (s) async {
          await s.setSaved('sample-1', on: true);
          await s.saveMyRestaurant(place('mine', level: QuickLevel.full).copyWith(showPhone: true));
          if (name != 'review') await s.approveShop('mine');
          await s.reportRestaurant('sample-1', ReportReason.other, note: 'It is closed');
          await s.warnShop('sample-1', 'Please update');
          await s.sendSupport(SupportTopic.other, 'The map is wrong', contact: 'a@example.com');
        },
      );
      if (name == 'today') state.selectTab(AppTab.feed);
      if (name == 'saved') state.selectTab(AppTab.saved);
      await tester.pumpAndSettle();
      if (screens[name] case final page?) await push(tester, page(state));
    }

    for (final name in screens.keys) {
      testWidgets('$name: everything to tap is large enough and has a name', (tester) async {
        final semantics = tester.ensureSemantics();
        await open(tester, name);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        semantics.dispose();
      });

      for (final language in ['en', 'ja']) {
        testWidgets('$name ($language) fits a small phone with text twice as large', (
          tester,
        ) async {
          tester.platformDispatcher.textScaleFactorTestValue = 2;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await open(tester, name, size: const Size(320, 6000), language: language);
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
