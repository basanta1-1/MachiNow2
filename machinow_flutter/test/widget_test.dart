import 'package:flutter_test/flutter_test.dart';
import 'package:machinow/src/app.dart';
import 'package:machinow/src/features/staff/setup_screen.dart';
import 'package:machinow/src/state/app_state.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

Future<AppState> pumpApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final state = await tester.runAsync(makeState);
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

Future<void> finish(WidgetTester tester, AppState state) async {
  await tester.pumpWidget(const SizedBox());
  state.dispose();
}

void main() {
  testWidgets('customer can filter by dish and open a read-only detail', (tester) async {
    final state = await pumpApp(tester);

    expect(find.textContaining('Spice Garden'), findsOneWidget);
    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Biryani'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Biryani'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Spice Garden'), findsNothing);
    expect(find.textContaining('Biryani Palace'), findsOneWidget);

    await tester.tap(find.textContaining('Biryani Palace'));
    await tester.pumpAndSettle();
    expect(find.text('Right now'.toUpperCase()), findsOneWidget);
    expect(find.text('Directions'), findsOneWidget);
    await tester.tap(find.text('Notify me'));
    await tester.pumpAndSettle();
    expect(find.text('Following'), findsOneWidget);
    expect(state.isFollowing(state.nearbyRestaurants(cuisine: 'Biryani').single.id), isTrue);

    // Customers get no buttons that change the status.
    expect(find.text('Full'), findsNothing);
    expect(find.byType(Switch), findsNothing);

    await finish(tester, state);
  });

  testWidgets('restaurant can set up, go live and update with one tap', (tester) async {
    final state = await pumpApp(tester);

    await tester.tap(find.text('Restaurant staff'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Set up your restaurant'));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, 'Restaurant name'), 'Test Momo');
    await tester.enterText(find.widgetWithText(TextFormField, 'Area'), 'Ebisu');
    await tester.enterText(find.widgetWithText(TextFormField, 'Number of seats'), '12');
    await tester.tap(find.widgetWithText(FilterChip, 'Momo'));
    await tapInSetup(tester, 'Pin at my current location');
    await tester.pumpAndSettle();
    await tapInSetup(tester, 'Save and go live');
    await tester.pumpAndSettle();

    expect(find.textContaining('Test Momo'), findsOneWidget);
    // Let the "You're live" message slide away.
    await tester.pump(const Duration(seconds: 5));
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

    await finish(tester, state);
  });

  testWidgets('setup refuses to save without a location pin', (tester) async {
    final state = await pumpApp(tester);
    await tester.tap(find.text('Restaurant staff'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Set up your restaurant'));
    await tester.pumpAndSettle();

    await tapInSetup(tester, 'Save and go live');
    await tester.pumpAndSettle();
    expect(find.text('Pin your restaurant so customers can find it'), findsOneWidget);
    expect(state.myRestaurant, isNull);

    await finish(tester, state);
  });

  testWidgets('language toggle switches the app to Japanese and remembers it', (tester) async {
    final state = await pumpApp(tester);
    expect(find.text('すべて'), findsNothing);

    await tester.tap(find.text('日本語'));
    await tester.pumpAndSettle();

    expect(state.languageCode, 'ja');
    expect(find.text('すべて'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    await finish(tester, state);
  });
}
