import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/link.dart';

import '../../domain/place_filters.dart';
import '../../domain/restaurant.dart';
import '../../state/app_state.dart';
import '../../text/texts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/actions.dart';
import '../../widgets/noren.dart';
import '../customer/customer_view.dart';
import '../customer/restaurant_row.dart';

/// The places of the Nearby list on a map. A sign looks the same here as in
/// the list, so an indigo cloth is always confirmed free seats.
class MapScreen extends StatefulWidget {
  const MapScreen({
    super.key,
    required this.state,
    this.query = '',
    this.filters = const {},
    this.tiles,
  });

  final AppState state;

  /// What was searched and filtered in the list.
  final String query;
  final Set<PlaceFilter> filters;

  /// Loads the map pictures. Tests pass their own.
  final TileProvider? tiles;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final _map = MapController();
  late final TileProvider _tiles = widget.tiles ?? NetworkTileProvider();
  String? _selected;
  bool _someTiles = false;
  bool _tilesFail = false;

  AppState get state => widget.state;

  LatLng get _here => LatLng(state.customerPosition.latitude, state.customerPosition.longitude);

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  /// The customer and the nearest few places. The rest is a pinch away.
  static const _firstPlaces = 5;

  CameraFit _firstView(List<Restaurant> shops) => CameraFit.coordinates(
    coordinates: [_here, for (final r in shops.take(_firstPlaces)) _pointOf(r)],
    padding: const EdgeInsets.fromLTRB(48, 80, 48, 64),
    maxZoom: 16,
  );

  void _tileFailed() {
    if (_tilesFail) return;
    _tilesFail = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  Widget _tile(BuildContext context, Widget tile, TileImage image) {
    if (!_someTiles && image.imageInfo != null) {
      _someTiles = true;
      if (_tilesFail) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) setState(() {});
        });
      }
    }
    return tile;
  }

  void _select(Restaurant r) {
    setState(() => _selected = r.id);
    _map.move(_pointOf(r), _map.camera.zoom);
  }

  void _zoom(double by) => _map.move(_map.camera.center, _map.camera.zoom + by);

  Future<void> _locate() async {
    await RestaurantActions.locate(context, state);
    if (mounted && state.usingRealLocation) _map.move(_here, 15);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: state,
    builder: (context, _) {
      final l10n = context.l10n;
      final palette = context.palette;
      final shops = state.nearbyRestaurants(query: widget.query, filters: widget.filters);
      final selected = shops.where((r) => r.id == _selected).firstOrNull;
      final narrowed = widget.query.trim().isNotEmpty || widget.filters.isNotEmpty;
      return Scaffold(
        appBar: AppBar(title: Text(narrowed ? l10n.placesMatch(shops.length) : l10n.mapTitle)),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(
                child: Stack(
                  children: [
                    FlutterMap(
                      mapController: _map,
                      options: MapOptions(
                        initialCameraFit: _firstView(shops),
                        minZoom: 6,
                        maxZoom: 18,
                        backgroundColor: palette.fill,
                        interactionOptions: const InteractionOptions(
                          flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                        ),
                        onTap: (_, _) => setState(() => _selected = null),
                      ),
                      children: [
                        ColorFiltered(
                          colorFilter: context.isDark ? _night : _paper,
                          child: TileLayer(
                            urlTemplate: _tileUrl,
                            userAgentPackageName: 'com.machinow.app',
                            maxNativeZoom: 18,
                            tileProvider: _tiles,
                            tileBuilder: _tile,
                            errorTileCallback: (_, _, _) => _tileFailed(),
                          ),
                        ),
                        _Signs(state: state, shops: shops, selected: _selected, onTap: _select),
                      ],
                    ),
                    if (_tilesFail && !_someTiles) const _NoPictures(),
                    Positioned(
                      right: Insets.md,
                      bottom: Insets.xxl + Insets.sm,
                      child: _Buttons(
                        onLocate: state.isLocating ? null : _locate,
                        onZoomIn: () => _zoom(1),
                        onZoomOut: () => _zoom(-1),
                      ),
                    ),
                    const Positioned(left: 0, bottom: 0, child: _Credit()),
                  ],
                ),
              ),
              if (selected != null) _card(selected),
            ],
          ),
        ),
      );
    },
  );

  Widget _card(Restaurant r) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.palette.canvas,
      border: Border(top: BorderSide(color: context.palette.line)),
    ),
    // Large text can make the row taller than half the screen.
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: 560,
        maxHeight: MediaQuery.sizeOf(context).height * 0.45,
      ),
      child: SingleChildScrollView(
        child: Semantics(
          liveRegion: true,
          child: RestaurantRow(
            key: ValueKey(r.id),
            restaurant: r,
            distanceMeters: state.distanceTo(r),
            now: state.now,
            photo: state.photoOf(r.id),
            saved: state.isSaved(r.id),
            onToggleSave: () => RestaurantActions.toggleSave(context, state, r),
            onTap: () => openRestaurant(context, state, r.id),
          ),
        ),
      ),
    ),
  );
}

LatLng _pointOf(Restaurant r) => LatLng(r.latitude, r.longitude);

/// The pale map of Japan's mapping agency (GSI). Free, also for business, with
/// a credit that links to the page below.
const _tileUrl = 'https://cyberjapandata.gsi.go.jp/xyz/pale/{z}/{x}/{y}.png';
final _creditUrl = Uri.parse('https://maps.gsi.go.jp/development/ichiran.html');

/// Fades the map onto the app's ivory, so the signs stand out.
const _paper = ColorFilter.matrix([
  0.60, 0, 0, 0, 97, //
  0, 0.60, 0, 0, 93, //
  0, 0, 0.60, 0, 85, //
  0, 0, 0, 1, 0,
]);

/// Light and dark swapped and faded, for dark mode.
const _night = ColorFilter.matrix([
  -0.14, -0.36, -0.07, 0, 170, //
  -0.14, -0.36, -0.07, 0, 166, //
  -0.14, -0.36, -0.07, 0, 162, //
  0, 0, 0, 1, 0,
]);

class _Signs extends StatelessWidget {
  const _Signs({
    required this.state,
    required this.shops,
    required this.selected,
    required this.onTap,
  });

  final AppState state;
  final List<Restaurant> shops;
  final String? selected;
  final void Function(Restaurant r) onTap;

  /// Zoomed out further, signs would cover each other and the map.
  static const _signsFrom = 12.5;

  @override
  Widget build(BuildContext context) {
    final small = MapCamera.of(context).zoom < _signsFrom;
    // What matters most is drawn last, on top.
    int layer(Restaurant r) =>
        r.id == selected ? 3 : Answer.values.length - 1 - r.answerAt(state.now).index;
    final ordered = [...shops]..sort((a, b) => layer(a).compareTo(layer(b)));
    return MarkerLayer(
      markers: [
        if (state.usingRealLocation)
          Marker(
            point: LatLng(state.customerPosition.latitude, state.customerPosition.longitude),
            width: 22,
            height: 22,
            child: const _You(),
          ),
        for (final r in ordered)
          Marker(
            key: ValueKey('sign-${r.id}'),
            point: _pointOf(r),
            width: 52,
            height: small && r.id != selected ? 48 : _Sign.height,
            alignment: small && r.id != selected ? Alignment.center : Alignment.topCenter,
            child: _Sign(
              restaurant: r,
              now: state.now,
              small: small && r.id != selected,
              selected: r.id == selected,
              onTap: () => onTap(r),
            ),
          ),
      ],
    );
  }
}

class _Sign extends StatelessWidget {
  const _Sign({
    required this.restaurant,
    required this.now,
    required this.small,
    required this.selected,
    required this.onTap,
  });

  static const height = 60.0;

  final Restaurant restaurant;
  final DateTime now;

  /// A square in the colour of the answer, without the dish.
  final bool small;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final answer = restaurant.answerAt(now);
    final note = confirmedText(context.l10n, restaurant, now);
    final edge = selected ? palette.brand : palette.ink;
    return Semantics(
      button: true,
      selected: selected,
      label: [restaurant.name, statusHeadline(context, restaurant, now), ?note].join(', '),
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: small
            ? Center(
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: answer == Answer.free ? AppColors.indigo : palette.canvas,
                    border: Border.all(
                      color: switch (answer) {
                        Answer.free => AppColors.ivory,
                        Answer.busy => palette.ink,
                        Answer.unsure => palette.inkFaint,
                      },
                      width: 2,
                    ),
                  ),
                ),
              )
            : Column(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: palette.canvas,
                      border: Border.all(color: edge, width: selected ? 3 : 1),
                    ),
                    child: FittedBox(
                      child: Noren(restaurant: restaurant, answer: answer, size: 44),
                    ),
                  ),
                  // Points at the door.
                  Container(width: 3, height: height - 52, color: edge),
                ],
              ),
      ),
    );
  }
}

/// Where the customer is.
class _You extends StatelessWidget {
  const _You();

  @override
  Widget build(BuildContext context) => Semantics(
    label: context.l10n.mapYou,
    child: DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: context.palette.brand,
        border: Border.all(color: context.palette.canvas, width: 4),
        boxShadow: const [BoxShadow(blurRadius: 4, color: Color(0x55000000))],
      ),
    ),
  );
}

class _Buttons extends StatelessWidget {
  const _Buttons({required this.onLocate, required this.onZoomIn, required this.onZoomOut});

  final VoidCallback? onLocate;
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    return Material(
      color: palette.canvas,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: palette.line),
        borderRadius: const BorderRadius.all(Corners.sm),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (icon, label, action) in [
            (Icons.my_location_rounded, l10n.useMyLocation, onLocate),
            (Icons.add_rounded, l10n.mapZoomIn, onZoomIn),
            (Icons.remove_rounded, l10n.mapZoomOut, onZoomOut),
          ])
            IconButton(
              tooltip: label,
              constraints: const BoxConstraints.tightFor(width: 48, height: 48),
              onPressed: action,
              icon: Icon(icon, color: palette.ink),
            ),
        ],
      ),
    );
  }
}

/// The credit the map's terms ask for: whose map it is, that it was changed,
/// and a link.
class _Credit extends StatelessWidget {
  const _Credit();

  @override
  Widget build(BuildContext context) => Link(
    uri: _creditUrl,
    target: LinkTarget.blank,
    builder: (context, open) => Semantics(
      link: true,
      child: InkWell(
        onTap: open,
        child: Container(
          color: context.palette.canvas.withValues(alpha: 0.85),
          constraints: const BoxConstraints(minHeight: 28),
          padding: const EdgeInsets.symmetric(horizontal: Insets.sm, vertical: Insets.xs),
          child: Text(
            context.l10n.mapCredit,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontSize: 12,
              color: context.palette.inkMuted,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ),
    ),
  );
}

class _NoPictures extends StatelessWidget {
  const _NoPictures();

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: Container(
      margin: const EdgeInsets.all(Insets.md),
      padding: const EdgeInsets.symmetric(horizontal: Insets.md, vertical: Insets.sm),
      decoration: BoxDecoration(
        color: context.palette.canvas,
        border: Border.all(color: context.palette.line),
        borderRadius: const BorderRadius.all(Corners.sm),
      ),
      child: Text(context.l10n.mapNoPictures, style: Theme.of(context).textTheme.bodyMedium),
    ),
  );
}
