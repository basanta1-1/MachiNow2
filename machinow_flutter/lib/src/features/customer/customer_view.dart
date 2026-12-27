import 'package:material_ui/material_ui.dart';

import '../../data/insights_store.dart';
import '../../domain/cuisines.dart';
import '../../domain/place_filters.dart';
import '../../domain/restaurant.dart';
import '../../state/app_state.dart';
import '../../text/texts.dart';
import '../../theme/app_theme.dart';
import '../../theme/header_styles.dart';
import '../../widgets/actions.dart';
import '../../widgets/common.dart';
import '../feed/story_viewer.dart';
import 'restaurant_card.dart';
import 'restaurant_detail_screen.dart';

/// Explore tab: a bold header with search, filter chips, then restaurants.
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

  void _openDetail(Restaurant restaurant) => openRestaurant(context, state, restaurant.id);

  @override
  Widget build(BuildContext context) {
    final results = state.nearbyRestaurants(
      query: _query,
      filters: _filters,
      sort: state.sortOrder,
    );

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _hero()),
        SliverPadding(
          padding: const EdgeInsets.only(top: Insets.lg),
          sliver: SliverToBoxAdapter(child: _filterChips()),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.lg, Insets.lg, Insets.sm),
          sliver: SliverToBoxAdapter(child: _resultsHeader(results.length)),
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
        else
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: Insets.lg),
            sliver: SliverList.separated(
              itemCount: results.length,
              separatorBuilder: (_, _) => const SizedBox(height: Insets.lg),
              itemBuilder: (context, i) {
                final r = results[i];
                return RestaurantCard(
                  key: ValueKey(r.id),
                  restaurant: r,
                  distanceMeters: state.distanceTo(r),
                  fromCustomer: state.usingRealLocation,
                  matched: matchedTags(r, query: _query, filters: _filters),
                  now: state.now,
                  photo: state.photoOf(r.id),
                  onOpenStory: state.todaysPostsOf(r.id).isEmpty
                      ? null
                      : () => openStories(context, state, r),
                  storySeen: !state.hasUnseenStory(r),
                  saved: state.isSaved(r.id),
                  onToggleSave: () => RestaurantActions.toggleSave(context, state, r),
                  onTap: () => _openDetail(r),
                );
              },
            ),
          ),
        if (!state.isLive) const SliverToBoxAdapter(child: _Footer()),
      ],
    );
  }

  Widget _hero() {
    final l10n = context.l10n;
    final seatsFree = state.seatsFreeCount;
    return HeaderBackground(
      style: state.headerStyle,
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.lg, Insets.lg, Insets.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const BrandMark(size: 32),
                const SizedBox(width: Insets.sm),
                const Expanded(
                  child: Text(
                    'MachiNow',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: const BoxDecoration(
                    color: Color(0x2EFFFFFF),
                    borderRadius: BorderRadius.all(Corners.pill),
                  ),
                  child: Text(
                    state.isLive ? l10n.appTagLive : l10n.appTagPreview,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Insets.lg),
            Text(
              l10n.heroHiAnon,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.heroTitle,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 30,
                height: 1.1,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.8,
              ),
            ),
            const SizedBox(height: Insets.md),
            Wrap(
              spacing: Insets.sm,
              runSpacing: Insets.sm,
              children: [
                _HeroChip(
                  icon: Icons.bolt_rounded,
                  label: l10n.heroSeatsFree(seatsFree),
                  onTap: seatsFree == 0
                      ? null
                      : () => setState(() => _filters.add(PlaceFilter.seatsFree)),
                ),
                _HeroChip(
                  icon: state.usingRealLocation ? Icons.my_location_rounded : Icons.place_rounded,
                  busy: state.isLocating,
                  label: state.isLocating ? l10n.locating : locationLabel(context, state),
                  onTap: () => RestaurantActions.locate(context, state),
                  trailing: state.isLocating
                      ? null
                      : state.usingRealLocation
                      ? l10n.updateLocation
                      : l10n.useMyLocation,
                ),
              ],
            ),
            const SizedBox(height: Insets.lg),
            TextField(
              controller: _searchController,
              onChanged: (value) => setState(() {
                // A search replaces the dish picked earlier, so Curry doesn't
                // hide the momo places. Seats free and the like stay on.
                if (_query.isEmpty && value.isNotEmpty) {
                  _filters.removeWhere((f) => f.isFoodChoice);
                }
                _query = value;
              }),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                prefixIcon: Icon(Icons.search_rounded, color: context.palette.inkMuted),
                hintText: l10n.searchHint,
                border: const OutlineInputBorder(
                  borderRadius: BorderRadius.all(Corners.pill),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: const OutlineInputBorder(
                  borderRadius: BorderRadius.all(Corners.pill),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: const OutlineInputBorder(
                  borderRadius: BorderRadius.all(Corners.pill),
                  borderSide: BorderSide(color: Colors.white, width: 2),
                ),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: l10n.clearSearch,
                        icon: const Icon(Icons.close_rounded),
                        onPressed: _clearSearch,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// "All" and "Seats free" stay put; the rest scrolls beside them, so there
  /// is always a visible way back.
  Widget _filterChips() {
    final useful = state.usefulFilters;
    final scrolling = PlaceFilter.values.where(
      (f) => f != PlaceFilter.seatsFree && (f != PlaceFilter.saved || state.savedIds.isNotEmpty),
    );
    return Row(
      children: [
        const SizedBox(width: Insets.lg),
        ChoiceChip(
          label: Text(context.l10n.filterAll),
          selected: _filters.isEmpty,
          showCheckmark: false,
          onSelected: (_) => _clearFilters(),
        ),
        const SizedBox(width: Insets.sm),
        // Seats come and go by the minute, so this one is never greyed out.
        _chip(PlaceFilter.seatsFree, enabled: true),
        Container(
          width: 1,
          height: 24,
          margin: const EdgeInsets.only(left: Insets.sm),
          color: context.palette.line,
        ),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(left: Insets.sm, right: Insets.lg),
            child: Row(
              spacing: Insets.sm,
              children: [
                for (final f in scrolling)
                  _chip(f, enabled: !state.hasLoaded || useful.contains(f) || _filters.contains(f)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _chip(PlaceFilter filter, {required bool enabled}) {
    final avatar = switch (filter) {
      PlaceFilter.seatsFree => Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: StatusStyle.of(context, LiveStatus.seatsFree).foreground,
          shape: BoxShape.circle,
        ),
      ),
      PlaceFilter.saved => const Icon(Icons.favorite_rounded, size: 16, color: AppColors.hotPink),
      PlaceFilter.under1000 || PlaceFilter.lateNight => null,
      _ => Text(cuisineLook(filter.tag!).emoji, style: const TextStyle(fontSize: 16, height: 1)),
    };
    return FilterChip(
      label: Text(filterLabel(context, filter)),
      avatar: avatar == null || enabled ? avatar : Opacity(opacity: 0.4, child: avatar),
      tooltip: enabled ? null : context.l10n.filterNoMatch,
      selected: _filters.contains(filter),
      showCheckmark: false,
      onSelected: enabled
          ? (on) => setState(() => on ? _filters.add(filter) : _filters.remove(filter))
          : null,
    );
  }

  void _clearFilters() => setState(_filters.clear);

  void _clearSearch() => setState(() {
    _searchController.clear();
    _query = '';
  });

  Widget _resultsHeader(int count) {
    final palette = context.palette;
    final l10n = context.l10n;
    final order = switch (state.sortOrder) {
      SortOrder.seatsFreeFirst => l10n.resultsFreeFirst,
      SortOrder.nearest when state.usingRealLocation => l10n.resultsNearestYou,
      SortOrder.nearest => l10n.resultsNearestShibuya,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.resultsCount(count),
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: palette.ink),
                  ),
                  Text(order, style: TextStyle(color: palette.inkMuted, fontSize: 13)),
                ],
              ),
            ),
            const SizedBox(width: Insets.sm),
            _SortToggle(value: state.sortOrder, onChanged: state.setSortOrder),
          ],
        ),
        if (_filters.isNotEmpty && count > 0)
          TextButton.icon(
            onPressed: _clearFilters,
            style: TextButton.styleFrom(padding: EdgeInsets.zero),
            icon: const Icon(Icons.close_rounded, size: 18),
            label: Text(l10n.clearFilters(_filters.length)),
          ),
      ],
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

/// Two-way pill: Nearest | Free first. Always visible, one tap, no menu.
class _SortToggle extends StatelessWidget {
  const _SortToggle({required this.value, required this.onChanged});

  final SortOrder value;
  final ValueChanged<SortOrder> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    Widget segment(SortOrder order, IconData icon, String label) {
      final selected = value == order;
      return Semantics(
        button: true,
        selected: selected,
        label: context.l10n.sortTooltip,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onChanged(order),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: selected ? palette.ink : Colors.transparent,
              borderRadius: const BorderRadius.all(Corners.pill),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 15, color: selected ? palette.canvas : palette.inkMuted),
                const SizedBox(width: 5),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: selected ? palette.canvas : palette.inkMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border.all(color: palette.line),
        borderRadius: const BorderRadius.all(Corners.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          segment(SortOrder.nearest, Icons.near_me_rounded, context.l10n.sortNearestShort),
          segment(SortOrder.seatsFreeFirst, Icons.bolt_rounded, context.l10n.sortSeatsFreeShort),
        ],
      ),
    );
  }
}

/// A see-through pill on the hero header.
class _HeroChip extends StatelessWidget {
  const _HeroChip({
    required this.icon,
    required this.label,
    this.onTap,
    this.trailing,
    this.busy = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final String? trailing;

  /// Shows a spinner in place of the icon.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13);
    return Material(
      color: const Color(0x2EFFFFFF),
      shape: const StadiumBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (busy)
                const SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              else
                Icon(icon, size: 16, color: Colors.white),
              const SizedBox(width: 6),
              Flexible(
                child: Text(label, style: style, overflow: TextOverflow.ellipsis),
              ),
              if (trailing case final action?) ...[
                const Text('  ·  ', style: style),
                Text(action, style: style.copyWith(decoration: TextDecoration.underline)),
              ],
            ],
          ),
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
        style: TextStyle(color: context.palette.inkFaint, fontSize: 13),
      ),
    );
  }
}
