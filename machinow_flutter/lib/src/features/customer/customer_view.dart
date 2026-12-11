import 'package:material_ui/material_ui.dart';

import '../../data/insights_store.dart';
import '../../domain/cuisines.dart';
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

/// What the chip row filters by. One at a time, like the mock.
sealed class _Filter {
  const _Filter();
}

class _SeatsFreeFilter extends _Filter {
  const _SeatsFreeFilter();
}

class _FollowingFilter extends _Filter {
  const _FollowingFilter();
}

class _CuisineFilter extends _Filter {
  const _CuisineFilter(this.cuisine);
  final String cuisine;
}

class _CustomerViewState extends State<CustomerView> {
  final _searchController = TextEditingController();
  String _query = '';
  _Filter? _filter;
  SortOrder _sort = SortOrder.nearest;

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
    final filter = _filter;
    final results = state.nearbyRestaurants(
      query: _query,
      seatsFreeOnly: filter is _SeatsFreeFilter,
      followedOnly: filter is _FollowingFilter,
      sort: _sort,
      cuisine: filter is _CuisineFilter ? filter.cuisine : null,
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
                : _EmptyResults(noneYet: !state.restaurants.any((r) => r.isApproved)),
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
                  now: state.now,
                  photo: state.photoOf(r.id),
                  onOpenStory: state.todaysPostsOf(r.id).isEmpty
                      ? null
                      : () => openStories(context, state, r),
                  storySeen: !state.hasUnseenStory(r),
                  saved: state.isFollowing(r.id),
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
                      : () => setState(() => _filter = const _SeatsFreeFilter()),
                ),
                _HeroChip(
                  icon: state.usingRealLocation ? Icons.my_location_rounded : Icons.place_rounded,
                  label: state.usingRealLocation
                      ? l10n.distancesFromYou
                      : l10n.distancesFromShibuya,
                  onTap: state.usingRealLocation ? null : state.locateCustomer,
                  trailing: state.usingRealLocation ? null : l10n.useMyLocation,
                ),
              ],
            ),
            const SizedBox(height: Insets.lg),
            TextField(
              controller: _searchController,
              onChanged: (value) => setState(() {
                // A search looks through every shop, so a chip picked
                // earlier (e.g. Curry) doesn't hide the momo places.
                if (_query.isEmpty && value.isNotEmpty) _filter = null;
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
                        onPressed: () => setState(() {
                          _searchController.clear();
                          _query = '';
                        }),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterChips() {
    Widget chip({
      required String label,
      required bool selected,
      required _Filter? value,
      Widget? avatar,
    }) {
      return Padding(
        padding: const EdgeInsets.only(right: Insets.sm),
        child: ChoiceChip(
          label: Text(label),
          avatar: avatar,
          selected: selected,
          showCheckmark: false,
          onSelected: (_) => setState(() => _filter = selected && value != null ? null : value),
        ),
      );
    }

    Widget emoji(String e) => Text(e, style: const TextStyle(fontSize: 16, height: 1));

    final filter = _filter;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: Insets.lg),
      child: Row(
        children: [
          chip(label: context.l10n.filterAll, selected: filter == null, value: null),
          chip(
            label: context.l10n.filterSeatsFree,
            selected: filter is _SeatsFreeFilter,
            value: const _SeatsFreeFilter(),
            avatar: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: StatusStyle.of(context, LiveStatus.seatsFree).foreground,
                shape: BoxShape.circle,
              ),
            ),
          ),
          if (state.followedIds.isNotEmpty)
            chip(
              label: context.l10n.navSaved,
              selected: filter is _FollowingFilter,
              value: const _FollowingFilter(),
              avatar: const Icon(Icons.favorite_rounded, size: 16, color: AppColors.hotPink),
            ),
          for (final cuisine in featuredCuisineFilters)
            chip(
              label: cuisineName(context, cuisine),
              selected: filter is _CuisineFilter && filter.cuisine == cuisine,
              value: _CuisineFilter(cuisine),
              avatar: emoji(cuisineLook(cuisine).emoji),
            ),
        ],
      ),
    );
  }

  Widget _resultsHeader(int count) {
    final palette = context.palette;
    return Row(
      children: [
        Expanded(
          child: Text(
            context.l10n.resultsCount(count),
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: palette.ink),
          ),
        ),
        _SortToggle(value: _sort, onChanged: (value) => setState(() => _sort = value)),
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
  const _HeroChip({required this.icon, required this.label, this.onTap, this.trailing});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final String? trailing;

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
  const _EmptyResults({required this.noneYet});

  /// No shop has joined yet (a brand-new area), not "nothing matches".
  final bool noneYet;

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
