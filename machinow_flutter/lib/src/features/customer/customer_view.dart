import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../data/insights_store.dart';
import '../../domain/place_filters.dart';
import '../../domain/restaurant.dart';
import '../../state/app_state.dart';
import '../../text/texts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/actions.dart';
import '../../widgets/common.dart';
import '../settings/settings_view.dart';
import 'dish_picker.dart';
import 'nearest_free_card.dart';
import 'restaurant_row.dart';
import 'restaurant_detail_screen.dart';

/// Nearby tab: how many places have seats free, search, filters, restaurants.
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
    _searchController.dispose();
    super.dispose();
  }

  /// From here on the list has two columns and the search sits beside the
  /// headline: tablets and desktop.
  static const wideFrom = 760.0;
  static const _maxWidth = 1120.0;

  @override
  Widget build(BuildContext context) {
    final results = state.nearbyRestaurants(
      query: _query,
      filters: _filters,
      sort: state.sortOrder,
    );
    // Places someone can go to now come first, whatever the sorting.
    final nearest = _nearestFree(results);
    final now = results.where((r) => r != nearest && _isLive(r.statusAt(state.now))).toList();
    final others = results.where((r) => !_isLive(r.statusAt(state.now))).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= wideFrom;
        final side = math.max(0.0, (constraints.maxWidth - _maxWidth) / 2) + (wide ? Insets.lg : 0);
        final gutter = EdgeInsets.symmetric(horizontal: side);
        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: gutter,
              sliver: SliverToBoxAdapter(child: _header(wide: wide)),
            ),
            SliverPadding(
              padding: gutter,
              sliver: SliverToBoxAdapter(
                child: DishPicker(
                  picked: _filters,
                  available: state.hasLoaded ? state.usefulFilters : null,
                  onTap: _toggle,
                ),
              ),
            ),
            SliverPadding(
              padding: gutter,
              sliver: SliverToBoxAdapter(child: _filterTabs()),
            ),
            if (nearest != null)
              SliverPadding(
                padding: gutter.add(
                  const EdgeInsets.fromLTRB(Insets.lg, Insets.lg, Insets.lg, Insets.xs),
                ),
                sliver: SliverToBoxAdapter(
                  child: NearestFreeCard(
                    restaurant: nearest,
                    distanceMeters: state.distanceTo(nearest),
                    now: state.now,
                    photo: state.photoOf(nearest.id),
                    onTap: () => openRestaurant(context, state, nearest.id),
                  ),
                ),
              ),
            if (results.isEmpty)
              SliverToBoxAdapter(
                child: !state.hasLoaded
                    ? const Padding(
                        padding: EdgeInsets.all(Insets.xxl),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    : _EmptyResults(
                        noneYet: !state.restaurants.any((r) => r.isApproved),
                        filterCount: _filters.length,
                        onClearFilters: _filters.isEmpty ? null : _clearFilters,
                        onClearSearch: _query.isEmpty ? null : _clearSearch,
                      ),
              )
            else ...[
              SliverPadding(
                padding: gutter,
                sliver: SliverToBoxAdapter(child: _resultsHeader(results.length)),
              ),
              if (now.isNotEmpty)
                SliverPadding(
                  padding: gutter,
                  sliver: _rows(now, columns: wide ? 2 : 1),
                ),
              if (others.isNotEmpty) ...[
                SliverPadding(
                  padding: gutter.add(
                    const EdgeInsets.fromLTRB(Insets.lg, Insets.xl, Insets.lg, 0),
                  ),
                  sliver: SliverToBoxAdapter(child: SectionLabel(context.l10n.homeOthers)),
                ),
                SliverPadding(
                  padding: gutter,
                  sliver: _rows(others, columns: wide ? 2 : 1),
                ),
              ],
            ],
            if (!state.isLive) const SliverToBoxAdapter(child: _Footer()),
          ],
        );
      },
    );
  }

  /// The place to go to right now, or null when no free seats are confirmed.
  /// Not while searching: whoever types a name wants that shop first.
  Restaurant? _nearestFree(List<Restaurant> results) {
    if (_query.trim().isNotEmpty) return null;
    final free = results.where(state.isConfirmedFree).toList()
      ..sort((a, b) => state.distanceTo(a).compareTo(state.distanceTo(b)));
    return free.firstOrNull;
  }

  static bool _isLive(LiveStatus status) => switch (status) {
    LiveStatus.seatsFree || LiveStatus.normal || LiveStatus.busy || LiveStatus.full => true,
    LiveStatus.closed || LiveStatus.outdated || LiveStatus.noLiveData => false,
  };

  Widget _rows(List<Restaurant> shops, {required int columns}) => RestaurantRows(
    state: state,
    shops: shops,
    columns: columns,
    matched: (r) => matchedTags(r, query: _query, filters: _filters),
  );

  Widget _header({required bool wide}) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final palette = context.palette;
    final answer = Semantics(
      header: true,
      child: Text(
        state.hasLoaded ? l10n.homeSeatsFree(state.seatsFreeCount) : l10n.homeChecking,
        style: text.displaySmall,
      ),
    );
    final place = Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          state.isLocating ? l10n.locating : locationLabel(context, state),
          style: text.bodyMedium?.copyWith(color: palette.inkMuted),
        ),
        if (!state.isLocating)
          TextButton(
            style: TextButton.styleFrom(
              minimumSize: const Size(48, 48),
              padding: const EdgeInsets.symmetric(horizontal: Insets.sm),
            ),
            onPressed: () => RestaurantActions.locate(context, state),
            child: Text(state.usingRealLocation ? l10n.updateLocation : l10n.useMyLocation),
          )
        else
          const SizedBox(height: 48),
      ],
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.sm, Insets.lg, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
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
          if (wide)
            Padding(
              padding: const EdgeInsets.only(top: Insets.lg, bottom: Insets.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [answer, place],
                    ),
                  ),
                  const SizedBox(width: Insets.xl),
                  Expanded(child: _search()),
                ],
              ),
            )
          else ...[
            const SizedBox(height: Insets.xs),
            answer,
            place,
            _search(),
            const SizedBox(height: Insets.sm),
          ],
        ],
      ),
    );
  }

  Widget _search() => TextField(
    controller: _searchController,
    onChanged: (value) => setState(() {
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

  /// "All" and "Seats free" stay put; the rest scrolls beside them, so there
  /// is always a visible way back.
  Widget _filterTabs() {
    final useful = state.usefulFilters;
    final scrolling = PlaceFilter.values.where(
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
          FilterTab(
            label: context.l10n.filterAll,
            selected: _filters.isEmpty,
            onTap: _clearFilters,
          ),
          // Seats come and go by the minute, so this one is never greyed out.
          _tab(PlaceFilter.seatsFree, enabled: true),
          Container(width: 1, height: 20, color: context.palette.line),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final f in scrolling)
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

  void _toggle(PlaceFilter filter) => setState(() {
    if (!_filters.remove(filter)) _filters.add(filter);
  });

  void _clearFilters() => setState(_filters.clear);

  void _clearSearch() => setState(() {
    _searchController.clear();
    _query = '';
  });

  Widget _resultsHeader(int count) {
    final palette = context.palette;
    final l10n = context.l10n;
    final muted = Theme.of(context).textTheme.bodySmall?.copyWith(color: palette.inkMuted);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Insets.lg),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: Insets.sm,
            children: [
              Text(l10n.resultsCount(count), style: muted),
              if (_filters.isNotEmpty)
                TextButton(
                  onPressed: _clearFilters,
                  style: TextButton.styleFrom(padding: EdgeInsets.zero),
                  child: Text(l10n.clearFilters(_filters.length)),
                ),
            ],
          ),
          _SortMenu(value: state.sortOrder, onChanged: state.setSortOrder),
        ],
      ),
    );
  }
}

/// Opens a restaurant's page. Shared by every list and by alerts.
void openRestaurant(BuildContext context, AppState state, String id) {
  state.recordInsight(id, InsightKind.view);
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => RestaurantDetailScreen(state: state, restaurantId: id),
    ),
  );
}

/// Restaurants under each other, or in two columns with a line under each row.
class RestaurantRows extends StatelessWidget {
  const RestaurantRows({
    super.key,
    required this.state,
    required this.shops,
    this.columns = 1,
    this.matched,
  });

  final AppState state;
  final List<Restaurant> shops;
  final int columns;
  final Set<String> Function(Restaurant r)? matched;

  @override
  Widget build(BuildContext context) => SliverList.builder(
    itemCount: (shops.length / columns).ceil(),
    itemBuilder: (context, i) {
      final row = shops.skip(i * columns).take(columns).toList();
      if (columns == 1) return _lined(context, _row(context, row.single));
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var c = 0; c < columns; c++) ...[
              if (c > 0) const SizedBox(width: Insets.xxl),
              Expanded(
                child: c < row.length
                    ? _lined(context, _row(context, row[c]))
                    : const SizedBox.shrink(),
              ),
            ],
          ],
        ),
      );
    },
  );

  Widget _lined(BuildContext context, Widget child) => DecoratedBox(
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: context.palette.line)),
    ),
    child: child,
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

class _SortMenu extends StatelessWidget {
  const _SortMenu({required this.value, required this.onChanged});

  final SortOrder value;
  final ValueChanged<SortOrder> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String label(SortOrder order) => switch (order) {
      SortOrder.nearest => l10n.sortNearest,
      SortOrder.seatsFreeFirst => l10n.sortSeatsFree,
    };
    return PopupMenuButton<SortOrder>(
      tooltip: l10n.sortTooltip,
      initialValue: value,
      onSelected: onChanged,
      itemBuilder: (_) => [
        for (final order in SortOrder.values)
          PopupMenuItem(value: order, child: Text(label(order))),
      ],
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label(value),
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: context.palette.ink, fontWeight: FontWeight.w700),
            ),
            const Icon(Icons.arrow_drop_down_rounded),
          ],
        ),
      ),
    );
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
