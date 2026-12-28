import 'package:material_ui/material_ui.dart';

import '../../data/insights_store.dart';
import '../../domain/formatters.dart';
import '../../domain/place_filters.dart';
import '../../domain/restaurant.dart';
import '../../state/app_state.dart';
import '../../text/texts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/actions.dart';
import '../../widgets/common.dart';
import '../map/map_screen.dart';
import '../settings/settings_view.dart';
import 'dish_picker.dart';
import 'best_place_card.dart';
import 'directions_button.dart';
import 'restaurant_row.dart';
import 'restaurant_detail_screen.dart';

/// Nearby tab: how many places have seats free, the best one to go to, search,
/// filters, and the rest grouped by answer.
class CustomerView extends StatefulWidget {
  const CustomerView({super.key, required this.state});

  final AppState state;

  @override
  State<CustomerView> createState() => _CustomerViewState();
}

class _CustomerViewState extends State<CustomerView> {
  final _searchController = TextEditingController();
  String _query = '';
  final _filters = <PlaceFilter>{};

  AppState get state => widget.state;

  @override
  void initState() {
    super.initState();
    state.locateCustomerOnce();
  }

  @override
  void dispose() {
    _scroll.dispose();
    _searchController.dispose();
    super.dispose();
  }

  /// From here on the answer stays on the left while the list scrolls beside
  /// it: tablets and desktop.
  static const wideFrom = 760.0;
  static const _maxWidth = 1120.0;

  final _scroll = ScrollController();

  bool get _narrowing => _query.trim().isNotEmpty || _filters.isNotEmpty;

  /// Whoever searches or filters wants the matches, so on a phone the answer
  /// card steps aside and the list starts at the top.
  void _change(VoidCallback change) {
    final before = _narrowing;
    setState(change);
    if (before != _narrowing && _scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final results = state.nearbyRestaurants(query: _query, filters: _filters);
    final list = LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= wideFrom;
        final showsAnswer = wide || !_narrowing;
        final best = showsAnswer ? _bestPlace() : null;
        final header = _header(best: best, showsAnswer: showsAnswer);
        final rows = [
          SliverToBoxAdapter(
            child: DishPicker(
              picked: _filters,
              available: state.hasLoaded ? state.usefulFilters : null,
              onTap: _toggle,
            ),
          ),
          SliverToBoxAdapter(child: _filterTabs()),
          ..._results(results, best: _narrowing ? null : best),
          if (!state.isLive) const SliverToBoxAdapter(child: _Footer()),
          // Room for the map button under the last place.
          const SliverToBoxAdapter(child: SizedBox(height: 72)),
        ];
        if (!wide) {
          return CustomScrollView(
            controller: _scroll,
            slivers: [
              SliverToBoxAdapter(child: header),
              ...rows,
            ],
          );
        }
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxWidth),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 400, child: SingleChildScrollView(primary: false, child: header)),
                Expanded(
                  child: CustomScrollView(
                    controller: _scroll,
                    slivers: [
                      const SliverToBoxAdapter(child: SizedBox(height: Insets.lg)),
                      ...rows,
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (results.isEmpty) return list;
    return Stack(
      children: [
        list,
        Positioned(
          left: 0,
          right: 0,
          bottom: Insets.md,
          child: Center(child: _mapButton()),
        ),
      ],
    );
  }

  /// Always within reach of the thumb, over the list.
  Widget _mapButton() => FilledButton.icon(
    key: const ValueKey('open-map'),
    style: FilledButton.styleFrom(
      backgroundColor: context.palette.ink,
      foregroundColor: context.palette.canvas,
      minimumSize: const Size(0, 48),
      elevation: 3,
    ),
    onPressed: () {
      FocusScope.of(context).unfocus();
      Navigator.of(context).push(
        WidePageRoute<void>(
          builder: (_) => MapScreen(state: state, query: _query, filters: {..._filters}),
        ),
      );
    },
    icon: const Icon(Icons.map_outlined, size: 20),
    label: Text(context.l10n.mapOpen),
  );

  /// Farther than this is another trip, not a place to eat now.
  static const _bestWithinMeters = 10000;

  /// Time to eat, on top of the way there.
  static const _timeToEat = Duration(minutes: 30);

  bool _worthGoing(Restaurant r) {
    // Without the customer's location, distances are only from Shibuya station.
    final meters = state.usingRealLocation ? state.distanceTo(r) : 0.0;
    final left = r.openFor(state.now);
    return meters <= _bestWithinMeters &&
        (left == null || left >= _timeToEat + Duration(minutes: walkMinutes(meters)));
  }

  /// The nearest place with confirmed free seats, or else the shortest wait
  /// posted lately. Null when no shop confirmed either.
  Restaurant? _bestPlace() {
    final nearest = state.nearbyRestaurants().where(_worthGoing);
    final free = nearest.where(state.isConfirmedFree).firstOrNull;
    if (free != null) return free;
    final waits = nearest.where(
      (r) =>
          r.answerAt(state.now) == Answer.busy && r.waitMinutes > 0 && (!state.isLive || !r.isDemo),
    );
    return waits.fold<Restaurant?>(
      null,
      (best, r) => best == null || r.waitMinutes < best.waitMinutes ? r : best,
    );
  }

  List<Widget> _results(List<Restaurant> results, {required Restaurant? best}) {
    final l10n = context.l10n;
    if (results.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: !state.hasLoaded
              ? const Padding(
                  padding: EdgeInsets.all(Insets.xxl),
                  child: Center(child: CircularProgressIndicator()),
                )
              : state.cannotConnect && state.restaurants.isEmpty
              ? const CannotConnect()
              : _EmptyResults(
                  noneYet: !state.restaurants.any((r) => r.isApproved),
                  filterCount: _filters.length,
                  onClearFilters: _filters.isEmpty ? null : _clearFilters,
                  onClearSearch: _query.isEmpty ? null : _clearSearch,
                ),
        ),
      ];
    }
    final bestIsFree = best?.answerAt(state.now) == Answer.free;
    return [
      if (_narrowing)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.lg, Insets.lg, 0),
            child: Text(
              l10n.placesMatch(results.length),
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: context.palette.inkMuted),
            ),
          ),
        ),
      ...groupedRows(
        context,
        state: state,
        shops: [
          for (final r in results)
            if (r.id != best?.id) r,
        ],
        freeTitle: bestIsFree ? l10n.groupAlsoFree : null,
        matched: (r) => matchedTags(r, query: _query, filters: _filters),
      ),
    ];
  }

  Widget _header({required Restaurant? best, required bool showsAnswer}) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.sm, Insets.lg, Insets.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            key: const ValueKey('brand'),
            children: [
              Text('MachiNow', style: text.titleMedium?.copyWith(color: palette.brandDark)),
              if (!state.isLive) ...[
                const SizedBox(width: Insets.sm),
                Expanded(
                  child: Text(
                    l10n.appTagPreview,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall?.copyWith(color: palette.inkMuted),
                  ),
                ),
              ] else
                const Spacer(),
              SettingsButton(state: state),
            ],
          ),
          if (showsAnswer) ...[
            Semantics(
              header: true,
              child: Text(
                state.hasLoaded && !(state.cannotConnect && state.restaurants.isEmpty)
                    ? l10n.homeSeatsFree(state.seatsFreeCount)
                    : l10n.homeChecking,
                style: text.displaySmall,
              ),
            ),
            _place(),
            if (best != null) ...[
              BestPlaceCard(
                restaurant: best,
                distanceMeters: state.distanceTo(best),
                now: state.now,
                photo: state.photoOf(best.id),
                onTap: () => openRestaurant(context, state, best.id),
                directions: DirectionsButton(
                  state: state,
                  restaurant: best,
                  style: best.answerAt(state.now) == Answer.free
                      ? FilledButton.styleFrom(
                          backgroundColor: AppColors.ivory,
                          foregroundColor: AppColors.charcoal,
                          minimumSize: const Size(0, 48),
                        )
                      : FilledButton.styleFrom(minimumSize: const Size(0, 48)),
                ),
              ),
              const SizedBox(height: Insets.lg),
            ],
          ],
          KeyedSubtree(key: const ValueKey('search'), child: _search()),
        ],
      ),
    );
  }

  Widget _place() => Wrap(
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Text(
        state.isLocating ? context.l10n.locating : locationLabel(context, state),
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: context.palette.inkMuted),
      ),
      if (!state.isLocating)
        TextButton(
          style: TextButton.styleFrom(
            minimumSize: const Size(48, 48),
            padding: const EdgeInsets.symmetric(horizontal: Insets.sm),
          ),
          onPressed: () => RestaurantActions.locate(context, state),
          child: Text(
            state.usingRealLocation ? context.l10n.updateLocation : context.l10n.useMyLocation,
          ),
        )
      else
        const SizedBox(height: 48),
    ],
  );

  Widget _search() => TextField(
    controller: _searchController,
    onChanged: (value) => _change(() {
      // A search replaces the dish picked earlier, so Curry doesn't hide the
      // momo places. Seats free and the like stay on.
      if (_query.isEmpty && value.isNotEmpty) _filters.removeWhere((f) => f.isFoodChoice);
      _query = value;
    }),
    textInputAction: TextInputAction.search,
    decoration: InputDecoration(
      prefixIcon: Icon(Icons.search_rounded, color: context.palette.inkMuted),
      hintText: context.l10n.searchHint,
      suffixIcon: _query.isEmpty
          ? null
          : IconButton(
              tooltip: context.l10n.clearSearch,
              icon: const Icon(Icons.close_rounded),
              onPressed: _clearSearch,
            ),
    ),
  );

  /// "Clear" stays put while the rest scrolls, so there is always a visible way
  /// back. Seats need no filter: the list is grouped by them.
  Widget _filterTabs() {
    final useful = state.usefulFilters;
    final shown = PlaceFilter.values.where(
      (f) =>
          f != PlaceFilter.seatsFree &&
          f.kind != FilterKind.dish &&
          (f != PlaceFilter.saved || state.savedIds.isNotEmpty),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.palette.line)),
      ),
      child: Row(
        children: [
          const SizedBox(width: Insets.lg - FilterTab.gap),
          if (_filters.isNotEmpty) ...[
            FilterTab(label: context.l10n.clear, selected: false, onTap: _clearFilters),
            Container(width: 1, height: 20, color: context.palette.line),
          ],
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final f in shown)
                    _tab(
                      f,
                      enabled: !state.hasLoaded || useful.contains(f) || _filters.contains(f),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tab(PlaceFilter filter, {required bool enabled}) {
    final on = _filters.contains(filter);
    return FilterTab(
      label: filterLabel(context, filter),
      selected: on,
      tooltip: enabled ? null : context.l10n.filterNoMatch,
      onTap: enabled ? () => _toggle(filter) : null,
    );
  }

  void _toggle(PlaceFilter filter) => _change(() {
    if (!_filters.remove(filter)) _filters.add(filter);
  });

  void _clearFilters() => _change(_filters.clear);

  void _clearSearch() => _change(() {
    _searchController.clear();
    _query = '';
  });
}

/// Opens a restaurant's page. Shared by every list and by alerts.
void openRestaurant(BuildContext context, AppState state, String id) {
  state.recordInsight(id, InsightKind.view);
  Navigator.of(context).push(
    WidePageRoute<void>(
      builder: (_) => RestaurantDetailScreen(state: state, restaurantId: id),
    ),
  );
}

/// [shops] under the three answers: free now, open but busy, not sure. Keeps
/// the order of [shops] inside each. Shared by Nearby and Saved.
List<Widget> groupedRows(
  BuildContext context, {
  required AppState state,
  required List<Restaurant> shops,
  String? freeTitle,
  Set<String> Function(Restaurant r)? matched,
  bool withBell = false,
}) {
  final l10n = context.l10n;
  return [
    for (final answer in Answer.values)
      if (shops.where((r) => r.answerAt(state.now) == answer).toList() case final group
          when group.isNotEmpty) ...[
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.xl, Insets.lg, 0),
          sliver: SliverToBoxAdapter(
            child: Semantics(
              header: true,
              child: Text(switch (answer) {
                Answer.free => freeTitle ?? l10n.groupFree,
                Answer.busy => l10n.groupBusy,
                Answer.unsure => l10n.homeOthers,
              }, style: Theme.of(context).textTheme.titleLarge),
            ),
          ),
        ),
        RestaurantRows(state: state, shops: group, matched: matched, withBell: withBell),
      ],
  ];
}

/// Restaurants under each other with a line under each.
class RestaurantRows extends StatelessWidget {
  const RestaurantRows({
    super.key,
    required this.state,
    required this.shops,
    this.matched,
    this.withBell = false,
  });

  final AppState state;
  final List<Restaurant> shops;
  final Set<String> Function(Restaurant r)? matched;

  /// Adds a switch for the seats-free alert to each row.
  final bool withBell;

  @override
  Widget build(BuildContext context) => SliverList.builder(
    itemCount: shops.length,
    itemBuilder: (context, i) => DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.palette.line)),
      ),
      child: _row(context, shops[i]),
    ),
  );

  Widget _row(BuildContext context, Restaurant r) => RestaurantRow(
    key: ValueKey(r.id),
    restaurant: r,
    distanceMeters: state.distanceTo(r),
    matched: matched?.call(r) ?? const {},
    now: state.now,
    photo: state.photoOf(r.id),
    saved: state.isSaved(r.id),
    onToggleSave: () => RestaurantActions.toggleSave(context, state, r),
    onToggleNotify: withBell && r.hasJoined
        ? () => RestaurantActions.toggleNotify(context, state, r)
        : null,
    notifying: state.isNotifying(r.id),
    onTap: () => openRestaurant(context, state, r.id),
  );
}

/// A filter that is underlined while it is on.
class FilterTab extends StatelessWidget {
  const FilterTab({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.tooltip,
  });

  /// Space on each side of the word, part of the tap area.
  static const gap = 11.0;

  final String label;
  final bool selected;

  /// Null greys it out.
  final VoidCallback? onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tab = Semantics(
      button: true,
      selected: selected,
      enabled: onTap != null,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          margin: const EdgeInsets.symmetric(horizontal: gap),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: selected ? palette.brand : Colors.transparent, width: 3),
              top: const BorderSide(color: Colors.transparent, width: 3),
            ),
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected
                  ? palette.ink
                  : onTap == null
                  ? palette.inkMuted.withValues(alpha: 0.5)
                  : palette.inkMuted,
            ),
          ),
        ),
      ),
    );
    return tooltip == null ? tab : Tooltip(message: tooltip, child: tab);
  }
}

class _EmptyResults extends StatelessWidget {
  const _EmptyResults({
    required this.noneYet,
    required this.filterCount,
    required this.onClearFilters,
    required this.onClearSearch,
  });

  /// No shop has joined yet (a brand-new area), not "nothing matches".
  final bool noneYet;
  final int filterCount;
  final VoidCallback? onClearFilters;
  final VoidCallback? onClearSearch;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Insets.xl, vertical: Insets.xxl),
      child: Column(
        children: [
          Icon(
            noneYet ? Icons.storefront_rounded : Icons.search_off_rounded,
            size: 40,
            color: palette.inkFaint,
          ),
          const SizedBox(height: Insets.md),
          Text(
            noneYet ? context.l10n.noShopsYetTitle : context.l10n.noResultsTitle,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
          const SizedBox(height: Insets.xs),
          Text(
            noneYet ? context.l10n.noShopsYetBody : context.l10n.noResultsBody,
            textAlign: TextAlign.center,
            style: TextStyle(color: palette.inkMuted),
          ),
          if (!noneYet) ...[
            const SizedBox(height: Insets.lg),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: Insets.sm,
              runSpacing: Insets.sm,
              children: [
                if (onClearSearch case final clear?)
                  OutlinedButton(onPressed: clear, child: Text(context.l10n.clearSearch)),
                if (onClearFilters case final clear?)
                  OutlinedButton(
                    onPressed: clear,
                    child: Text(context.l10n.clearFilters(filterCount)),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.xl, Insets.lg, Insets.xxl),
      child: Text(
        context.l10n.previewNote,
        textAlign: TextAlign.center,
        style: TextStyle(color: context.palette.inkFaint, fontSize: 14),
      ),
    );
  }
}
