import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:machinow/src/domain/restaurant.dart';
import 'package:machinow/src/features/customer/restaurant_detail_screen.dart';
import 'package:machinow/src/features/customer/restaurant_row.dart';
import 'package:machinow/src/features/map/map_screen.dart';
import 'package:machinow/src/services/location_service.dart';
import 'package:machinow/src/state/app_state.dart';
import 'package:machinow/src/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/link.dart';

import 'helpers.dart';
import 'launch_checks_test.dart' show FakeServer, arrive, place, push, show;

class _Tiles extends TileProvider {
  _Tiles({this.work = true});

  final bool work;

  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) => work
      ? const AssetImage('assets/dishes/momo.png')
      : const AssetImage('assets/there-is-no-such-picture.png');
}

const _phone = Size(390, 844);

Finder sign(String id) => find.byKey(ValueKey('sign-$id'));

Future<AppState> showMap(
  WidgetTester tester,
  FakeServer server, {
  bool tilesWork = true,
  LocationService? location,
}) async {
  final state = location == null
      ? await show(tester, server: server, size: _phone)
      : await show(tester, server: server, size: _phone, location: location);
  await push(
    tester,
    MapScreen(
      state: state,
      tiles: _Tiles(work: tilesWork),
    ),
  );
  return state;
}

void main() {
  testWidgets('the button on Nearby opens the map with the same search', (tester) async {
    await show(
      tester,
      server: FakeServer([place('spice'), place('himalaya', north: 0.002)]),
      size: _phone,
    );
    await tester.enterText(find.byType(TextField), 'himalaya');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('open-map')));
    await tester.pumpAndSettle();
    expect(tester.widget<MapScreen>(find.byType(MapScreen)).query, 'himalaya');
    expect(sign('himalaya'), findsOne);
    expect(sign('spice'), findsNothing);
  });

  testWidgets('without places there is no map button', (tester) async {
    await show(tester, server: FakeServer([]), size: _phone);
    expect(find.byKey(const ValueKey('open-map')), findsNothing);
  });

  testWidgets('says out loud what each sign means', (tester) async {
    final handle = tester.ensureSemantics();
    await showMap(
      tester,
      FakeServer([
        place('a'),
        place('b', north: 0.003, level: QuickLevel.full),
        place('c', north: -0.003, age: const Duration(hours: 3)),
      ]),
    );
    expect(find.bySemanticsLabel(RegExp('Shop a, Seats free, Confirmed')), findsOne);
    expect(find.bySemanticsLabel(RegExp('Shop b, Full')), findsOne);
    expect(find.bySemanticsLabel(RegExp('Shop c, .*[Nn]ot confirmed')), findsOne);
    handle.dispose();
  });

  testWidgets('hides shops that are not approved', (tester) async {
    await showMap(
      tester,
      FakeServer([place('a'), place('b', north: 0.002, review: ReviewStatus.pending)]),
    );
    expect(sign('a'), findsOne);
    expect(sign('b'), findsNothing);
  });

  testWidgets('a sign shows the shop, and the shop opens its page', (tester) async {
    await showMap(tester, FakeServer([place('a'), place('b', north: 0.003)]));
    expect(find.byType(RestaurantRow), findsNothing);
    await tester.tap(sign('b'));
    await tester.pumpAndSettle();
    expect(tester.widget<RestaurantRow>(find.byType(RestaurantRow)).restaurant.id, 'b');
    await tester.tap(find.text('Shop b'));
    await tester.pumpAndSettle();
    expect(find.byType(RestaurantDetailScreen), findsOne);
  });

  testWidgets('follows the shop while it is open', (tester) async {
    final server = FakeServer([place('a')]);
    await showMap(tester, server);
    await tester.tap(sign('a'));
    await tester.pumpAndSettle();
    expect(find.text('Seats free'), findsOne);
    server.send([place('a', level: QuickLevel.full)]);
    await arrive(tester);
    expect(find.text('Seats free'), findsNothing);
    // Taken off MachiNow.
    server.send([place('z')]);
    await arrive(tester);
    expect(find.byType(RestaurantRow), findsNothing);
  });

  testWidgets('shows "you" only with a real location', (tester) async {
    final handle = tester.ensureSemantics();
    await showMap(
      tester,
      FakeServer([place('a')]),
      location: const FakeLocation((point: null, problem: LocationProblem.denied)),
    );
    expect(find.bySemanticsLabel('You are here'), findsNothing);
    handle.dispose();
  });

  testWidgets('shows "you" once located', (tester) async {
    final handle = tester.ensureSemantics();
    final state = await showMap(
      tester,
      FakeServer([place('a')]),
      location: const FakeLocation((
        point: (latitude: 35.6595, longitude: 139.7005),
        problem: null,
      )),
    );
    if (!state.usingRealLocation) {
      await tester.tap(find.byTooltip('Use my location'));
      await arrive(tester);
    }
    expect(find.bySemanticsLabel('You are here'), findsOne);
    handle.dispose();
  });

  testWidgets('says so when the map pictures fail, and keeps the places', (tester) async {
    await showMap(tester, FakeServer([place('a')]), tilesWork: false);
    await arrive(tester);
    expect(find.textContaining("map pictures can't load"), findsOne);
    expect(sign('a'), findsOne);
  });

  testWidgets('credits the map and links to it', (tester) async {
    await showMap(tester, FakeServer([place('a')]));
    expect(find.textContaining('GSI Tiles'), findsOne);
    expect(
      tester.widget<Link>(find.byType(Link)).uri.toString(),
      'https://maps.gsi.go.jp/development/ichiran.html',
    );
    expect(find.textContaining("map pictures can't load"), findsNothing);
  });

  testWidgets('zooms with buttons', (tester) async {
    await showMap(tester, FakeServer([place('a')]));
    double zoom() => MapCamera.of(tester.element(find.byType(MarkerLayer))).zoom;
    final before = zoom();
    await tester.tap(find.byTooltip('Zoom out'));
    await tester.pumpAndSettle();
    expect(zoom(), before - 1);
    await tester.tap(find.byTooltip('Zoom in'));
    await tester.pumpAndSettle();
    expect(zoom(), before);
  });

  for (final (name, theme) in [('light', lightTheme), ('dark', darkTheme)]) {
    testWidgets('fits a small phone with large text, $name', (tester) async {
      final state = await show(
        tester,
        server: FakeServer([place('a')]),
        size: const Size(320, 568),
      );
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await push(
        tester,
        Theme(
          data: theme,
          child: MapScreen(state: state, tiles: _Tiles()),
        ),
      );
      await tester.tap(sign('a'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
