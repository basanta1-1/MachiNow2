import 'package:flutter_test/flutter_test.dart';
import 'package:machinow/src/app.dart';
import 'package:machinow/src/domain/place_filters.dart';
import 'package:machinow/src/features/customer/customer_view.dart';
import 'package:machinow/src/features/customer/dish_picker.dart';
import 'package:machinow/src/features/customer/restaurant_row.dart';
import 'package:machinow/src/features/settings/settings_view.dart';
import 'package:machinow/src/features/staff/setup_screen.dart';
import 'package:machinow/src/services/location_service.dart';
import 'package:machinow/src/services/share_service.dart';
import 'package:machinow/src/state/app_state.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

Future<AppState> pumpApp(
  WidgetTester tester, {
  ShareService share = const ShareService(),
  Map<String, Object> prefs = const {'role': 'customer'},
  bool isAdmin = true,
  LocationService location = const FakeLocation(),
  Size size = const Size(390, 844),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final state = await tester.runAsync(
    () => makeState(share: share, prefs: prefs, isAdmin: isAdmin, location: location),
  );
  await tester.pumpWidget(MachiNowApp(state: state!));
  await tester.pumpAndSettle();
  return state;
}

Finder setupScrollable() =>
    find.descendant(of: find.byType(SetupScreen), matching: find.byType(Scrollable)).first;

/// Scrolls the setup form until [label] is fully on screen, then taps it.
Future<void> tapInSetup(WidgetTester tester, String label) async {
  final target = find.text(label);
  await tester.scrollUntilVisible(target, 200, scrollable: setupScrollable());
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
}

/// The shop side lives under Settings, not in the main tabs.
Future<void> openOwnerSide(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Settings'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Switch to restaurant owner'));
  await tester.pumpAndSettle();
  // First what owners get, then the account.
  await tester.scrollUntilVisible(
    find.text('Sign up your restaurant'),
    200,
    scrollable: find.byType(Scrollable).last,
  );
  await tester.tap(find.text('Sign up your restaurant'));
  await tester.pumpAndSettle();
  // Guests sign in before they can run a shop.
  await tester.tap(find.text('Continue with Google'));
  await tester.pumpAndSettle();
}

Future<void> finish(WidgetTester tester, AppState state) async {
  await tester.pumpWidget(const SizedBox());
  state.dispose();
}

void main() {
  testWidgets('customer can filter by dish and open a read-only detail', (tester) async {
    final state = await pumpApp(tester);

    expect(find.textContaining('Spice Garden'), findsOneWidget);
    await tester.ensureVisible(
      find.descendant(of: find.byType(DishPicker), matching: find.text('Biryani')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(DishPicker), matching: find.text('Biryani')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Spice Garden'), findsNothing);
    expect(find.textContaining('Biryani Palace'), findsOneWidget);

    await tester.tap(find.textContaining('Biryani Palace'));
    await tester.pumpAndSettle();
    expect(find.text('Confirmed 8 min ago'), findsOneWidget);
    expect(find.text('Directions'), findsOneWidget);
    await tester.tap(find.text('Notify me'));
    await tester.pumpAndSettle();
    expect(find.text('Alert on'), findsOneWidget);
    final id = state.nearbyRestaurants(filters: {PlaceFilter.biryani}).single.id;
    expect(state.isNotifying(id), isTrue);
    expect(state.isSaved(id), isFalse, reason: 'alerts and saving are separate');

    // Customers get no buttons that change the status.
    expect(find.text('Full'), findsNothing);
    expect(find.byType(Switch), findsNothing);

    await finish(tester, state);
  });

  testWidgets('restaurant can set up, go live and update with one tap', (tester) async {
    final state = await pumpApp(tester);

    await openOwnerSide(tester);
    await tester.tap(find.text('Set up your restaurant'));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, 'Restaurant name'), 'Test Momo');
    await tester.enterText(find.widgetWithText(TextFormField, 'Area'), 'Ebisu');
    await tester.enterText(find.widgetWithText(TextFormField, 'Number of seats'), '12');
    await tester.enterText(find.widgetWithText(TextFormField, 'Shop phone number'), '03-1234-5678');
    await tapInSetup(tester, 'Momo');
    await tapInSetup(tester, 'Pin at my current location');
    await tester.pumpAndSettle();
    // Without the permit and shop-front photos the shop can't go to review.
    await tapInSetup(tester, 'Save and go live');
    await tester.pumpAndSettle();
    expect(find.textContaining('Some required details are missing'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Photo of your shop front'),
      -200,
      scrollable: setupScrollable(),
    );
    await tester.pumpAndSettle();
    expect(find.text('Required: add a photo to send for review'), findsNWidgets(2));
    for (var i = 0; i < 2; i++) {
      await tester.ensureVisible(find.text('Add').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add').first);
      await tester.pumpAndSettle();
    }
    expect(find.text('Required: add a photo to send for review'), findsNothing);
    // Let the "missing details" message slide away from the Save button.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tapInSetup(tester, 'Save and go live');
    await tester.pumpAndSettle();

    expect(find.textContaining('Test Momo'), findsOneWidget);
    // Let the "You're live" message slide away.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    // The cover photo panel sits above the status buttons now.
    await tester.scrollUntilVisible(
      find.text('Full'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Full'));
    await tester.pumpAndSettle();
    expect(state.myRestaurant!.statusAt(testNow).name, 'full');

    await tester.scrollUntilVisible(
      find.text('Undo last tap'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Undo last tap'));
    await tester.pumpAndSettle();
    expect(state.myRestaurant!.statusAt(testNow).name, 'seatsFree');

    // Post today's special to Today.
    await tester.scrollUntilVisible(
      find.text('New post'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('New post'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Momo set ¥900 today');
    await tester.pumpAndSettle();
    // No photo yet: Post is off and the screen says why.
    expect(find.text('Add a photo to post. Every post has one.'), findsOneWidget);
    await tester.tap(find.text('Post'));
    await tester.pumpAndSettle();
    expect(state.myLivePosts, isEmpty);
    await tester.tap(find.text('Add photo'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Post'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Post'));
    await tester.pumpAndSettle();
    expect(state.myLivePosts.single.text, 'Momo set ¥900 today');
    expect(find.text('Momo set ¥900 today'), findsOneWidget);

    await finish(tester, state);
  });

  testWidgets('setup refuses to save without a location pin', (tester) async {
    final state = await pumpApp(tester);
    await openOwnerSide(tester);
    await tester.tap(find.text('Set up your restaurant'));
    await tester.pumpAndSettle();

    await tapInSetup(tester, 'Save and go live');
    await tester.pumpAndSettle();
    expect(find.text('Pin your restaurant so customers can find it'), findsOneWidget);
    expect(state.myRestaurant, isNull);

    await finish(tester, state);
  });

  testWidgets('settings switch the app to Japanese and dark mode', (tester) async {
    final state = await pumpApp(tester);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Dark'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Dark'));
    await tester.pumpAndSettle();
    expect(state.theme, 'dark');
    expect(Theme.of(tester.element(find.byType(SettingsView))).brightness, Brightness.dark);

    await tester.ensureVisible(find.widgetWithText(ChoiceChip, '日本語'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, '日本語'));
    await tester.pumpAndSettle();
    expect(state.languageCode, 'ja');
    expect(find.text('言語'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('近く'), findsOneWidget);
    await finish(tester, state);
  });

  testWidgets('hearting a card saves it and it shows in the Saved tab', (tester) async {
    final state = await pumpApp(tester);
    await tester.tap(find.byTooltip('Save').first);
    await tester.pumpAndSettle();
    expect(state.savedIds, hasLength(1));

    await tester.tap(find.text('Saved').last);
    await tester.pumpAndSettle();
    expect(find.text('Saved spots'), findsOneWidget);
    expect(find.byType(RestaurantRow), findsOneWidget);

    await tester.tap(find.byTooltip('Remove from saved'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing saved yet'), findsOneWidget);
    await finish(tester, state);
  });

  testWidgets('share on a restaurant page sends status and a map link', (tester) async {
    final share = FakeShare();
    final state = await pumpApp(tester, share: share);
    await tester.ensureVisible(find.textContaining('Spice Garden'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Spice Garden'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Share'));
    await tester.pumpAndSettle();

    expect(share.sent.single, contains('Spice Garden'));
    expect(share.sent.single, contains('Seats free'));
    expect(share.sent.single, contains('https://www.google.com/maps/dir/'));
    await finish(tester, state);
  });

  testWidgets('customers can report a shop once, and there is no shop tab', (tester) async {
    final state = await pumpApp(tester);
    expect(find.text('My shop'), findsNothing);

    await tester.ensureVisible(find.textContaining('Spice Garden'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Spice Garden'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Report this shop'));
    await tester.pumpAndSettle();
    // "Something else" asks what is wrong before it can be sent.
    await tester.tap(find.text('Something else'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send report'));
    await tester.pumpAndSettle();
    expect(find.text("Please tell us what's wrong."), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'They closed in November.');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send report'));
    await tester.pumpAndSettle();
    expect(find.text("Thanks. We'll check this shop."), findsOneWidget);
    final id = state.nearbyRestaurants(query: 'Spice Garden').single.id;
    expect(state.hasReported(id), isTrue);
    expect(state.shopReports.single.note, 'They closed in November.');
    await finish(tester, state);
  });

  testWidgets('first launch asks once: hungry or restaurant, then remembers', (tester) async {
    final state = await pumpApp(tester, prefs: const {});
    expect(find.text("Find a place to eat"), findsOneWidget);
    expect(find.text('I run a restaurant'), findsOneWidget);

    await tester.tap(find.text('I run a restaurant'));
    await tester.pumpAndSettle();
    expect(find.text('Sign up your restaurant'), findsOneWidget);
    expect(find.text('I already have an account: log in'), findsOneWidget);
    await tester.tap(find.text('I already have an account: log in'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();
    expect(state.role, UserRole.owner);
    expect(state.accountProvider, 'Google');
    expect(find.text('MachiNow for restaurants'), findsOneWidget);
    expect(find.text('Nearby'), findsNothing);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Switch to customer'));
    await tester.pumpAndSettle();
    expect(state.role, UserRole.customer);
    expect(find.byType(CustomerView), findsOneWidget);
    await finish(tester, state);
  });

  testWidgets('a new shop stays hidden until the team approves it', (tester) async {
    final state = await pumpApp(tester);
    expect(find.textContaining('Everest Momo Bar'), findsNothing);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Review new shops'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Review new shops'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Everest Momo Bar'), findsOneWidget);
    expect(find.text('03-0000-0199'), findsOneWidget);

    await tester.tap(find.text('Approve'));
    await tester.pumpAndSettle();
    expect(find.text('No shops waiting. New sign-ups show up here.'), findsOneWidget);
    final shop = state.restaurantById('sample-9')!;
    expect([shop.isApproved, shop.isVerified], [true, true]);
    expect(state.nearbyRestaurants().map((r) => r.id), contains('sample-9'));
    await finish(tester, state);
  });

  testWidgets('normal users never see the MachiNow team tools', (tester) async {
    final state = await pumpApp(tester, isAdmin: false);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Open-source licenses'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('MachiNow team'), findsNothing);
    expect(find.text('Review new shops'), findsNothing);
    await finish(tester, state);
  });

  testWidgets('customers can explore without signing in', (tester) async {
    final state = await pumpApp(tester, prefs: const {});
    await tester.tap(find.text("Find a place to eat"));
    await tester.pumpAndSettle();
    expect(find.text('Log in or sign up'), findsOneWidget);
    await tester.tap(find.text('Explore without signing in'));
    await tester.pumpAndSettle();
    expect(state.role, UserRole.customer);
    expect(state.isSignedIn, isFalse);
    expect(find.byType(CustomerView), findsOneWidget);
    await finish(tester, state);
  });

  testWidgets('owners don\'t see customer-only settings, and everyone has Help', (tester) async {
    final state = await pumpApp(
      tester,
      prefs: const {'role': 'owner', 'account_provider': 'google'},
    );
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Seats-free alerts'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('Delete account'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.scrollUntilVisible(
      find.text('Help & FAQ'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    // Scroll a bit more so the tile clears the bottom bar.
    await tester.drag(find.byType(Scrollable).last, const Offset(0, -200));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Help & FAQ'));
    await tester.pumpAndSettle();
    expect(find.text("What's the fastest way to update?"), findsOneWidget);
    await finish(tester, state);
  });

  testWidgets('typing a search clears a dish chip so every match shows', (tester) async {
    final state = await pumpApp(tester);
    await tester.ensureVisible(
      find.descendant(of: find.byType(DishPicker), matching: find.text('Biryani')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(DishPicker), matching: find.text('Biryani')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'momo');
    await tester.pumpAndSettle();
    expect(find.textContaining('Himalaya Momo House'), findsOneWidget);
    await finish(tester, state);
  });
}
