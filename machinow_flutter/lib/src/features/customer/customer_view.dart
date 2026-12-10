import 'package:material_ui/material_ui.dart';

import '../../domain/cuisines.dart';
import '../../domain/restaurant.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import 'restaurant_card.dart';
import 'restaurant_detail_screen.dart';
import '../../text/texts.dart';

/// Customer home: who you are, search, filters and nearby restaurants.
class CustomerView extends StatefulWidget {
  const CustomerView({super.key, required this.state});

  final AppState state;

  @override
  State<CustomerView> createState() => _CustomerViewState();
}

/// A filter chip is either "seats free now" or a cuisine.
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

  void _openDetail(Restaurant restaurant) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RestaurantDetailScreen(state: state, restaurantId: restaurant.id),
      ),
    );
  }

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
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.lg, Insets.lg, 0),
          sliver: SliverList.list(
            children: [
              _WhoAndWhere(state: state),
              const SizedBox(height: Insets.lg),
              TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search_rounded, color: AppColors.inkMuted),
                  hintText: context.l10n.searchHint,
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: context.l10n.clearSearch,
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => setState(() {
                            _searchController.clear();
                            _query = '';
                          }),
                        ),
                ),
              ),
              const SizedBox(height: Insets.md),
            ],
          ),
        ),
        SliverToBoxAdapter(child: _filterChips()),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.lg, Insets.lg, Insets.sm),
          sliver: SliverToBoxAdapter(child: _resultsHeader(results.length)),
        ),
        if (results.isEmpty)
          const SliverToBoxAdapter(child: _EmptyResults())
        else
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: Insets.lg),
            sliver: SliverList.separated(
              itemCount: results.length,
              separatorBuilder: (_, _) => const SizedBox(height: Insets.md),
              itemBuilder: (context, i) => RestaurantCard(
                restaurant: results[i],
                distanceMeters: state.distanceTo(results[i]),
                now: state.now,
                onTap: () => _openDetail(results[i]),
              ),
            ),
          ),
        SliverToBoxAdapter(child: _Footer(state: state)),
      ],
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
                color: StatusStyle.of(LiveStatus.seatsFree).foreground,
                shape: BoxShape.circle,
              ),
            ),
          ),
          if (state.followedIds.isNotEmpty)
            chip(
              label: context.l10n.filterFollowing,
              selected: filter is _FollowingFilter,
              value: const _FollowingFilter(),
              avatar: Icon(
                Icons.notifications_active_rounded,
                size: 16,
                color: filter is _FollowingFilter ? Colors.white : AppColors.brand,
              ),
            ),
          for (final cuisine in featuredCuisineFilters)
            chip(
              label: cuisineName(context, cuisine),
              selected: filter is _CuisineFilter && filter.cuisine == cuisine,
              value: _CuisineFilter(cuisine),
            ),
        ],
      ),
    );
  }

  Widget _resultsHeader(int count) {
    return Row(
      children: [
        Expanded(
          child: Text(
            context.l10n.resultsCount(count),
            style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.inkMuted),
          ),
        ),
        PopupMenuButton<SortOrder>(
          tooltip: context.l10n.sortTooltip,
          initialValue: _sort,
          onSelected: (value) => setState(() => _sort = value),
          itemBuilder: (_) => [
            PopupMenuItem(value: SortOrder.nearest, child: Text(context.l10n.sortNearest)),
            PopupMenuItem(value: SortOrder.seatsFreeFirst, child: Text(context.l10n.sortSeatsFree)),
          ],
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: Insets.xs),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.swap_vert_rounded, size: 18, color: AppColors.brand),
                const SizedBox(width: 4),
                Text(
                  _sort == SortOrder.nearest
                      ? context.l10n.sortNearest
                      : context.l10n.sortSeatsFree,
                  style: const TextStyle(
                    color: AppColors.brand,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Sign-in (name only, for now) and where distances are measured from.
class _WhoAndWhere extends StatefulWidget {
  const _WhoAndWhere({required this.state});

  final AppState state;

  @override
  State<_WhoAndWhere> createState() => _WhoAndWhereState();
}

class _WhoAndWhereState extends State<_WhoAndWhere> {
  final _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    await widget.state.signIn(name);
    _nameController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final name = state.customerName;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (name == null)
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _nameController,
                    maxLength: 40,
                    textCapitalization: TextCapitalization.words,
                    onSubmitted: (_) => _signIn(),
                    decoration: InputDecoration(hintText: context.l10n.yourName, counterText: ''),
                  ),
                ),
                const SizedBox(width: Insets.sm),
                FilledButton(onPressed: _signIn, child: Text(context.l10n.signIn)),
              ],
            )
          else
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: AppColors.brandSoft,
                  child: Text(
                    name.characters.first.toUpperCase(),
                    style: const TextStyle(color: AppColors.brandDark, fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(width: Insets.md),
                Expanded(
                  child: Text(
                    context.l10n.hiName(name),
                    style: Theme.of(context).textTheme.titleMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                TextButton(onPressed: state.signOut, child: Text(context.l10n.signOut)),
              ],
            ),
          const SizedBox(height: Insets.md),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: Insets.md, vertical: 10),
            decoration: const BoxDecoration(
              color: AppColors.fill,
              borderRadius: BorderRadius.all(Corners.sm),
            ),
            child: Row(
              children: [
                const Icon(Icons.place_outlined, size: 18, color: AppColors.brand),
                const SizedBox(width: Insets.sm),
                Expanded(
                  child: Text(
                    state.usingRealLocation
                        ? context.l10n.distancesFromYou
                        : context.l10n.distancesFromShibuya,
                    style: const TextStyle(color: AppColors.inkMuted, fontWeight: FontWeight.w500),
                  ),
                ),
                if (!state.usingRealLocation)
                  Flexible(
                    child: GestureDetector(
                      onTap: state.locateCustomer,
                      child: Text(
                        context.l10n.useMyLocation,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: AppColors.brand, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyResults extends StatelessWidget {
  const _EmptyResults();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Insets.xl, vertical: Insets.xxl),
      child: Column(
        children: [
          const Icon(Icons.search_off_rounded, size: 40, color: AppColors.inkFaint),
          const SizedBox(height: Insets.md),
          Text(
            context.l10n.noResultsTitle,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
          const SizedBox(height: Insets.xs),
          Text(context.l10n.noResultsBody, style: const TextStyle(color: AppColors.inkMuted)),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.state});

  final AppState state;

  Future<void> _confirmRestore(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.restoreTitle),
        content: Text(context.l10n.restoreBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.restore),
          ),
        ],
      ),
    );
    if (confirmed == true) await state.restoreSampleRestaurants();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.xl, Insets.lg, Insets.xxl),
      child: Column(
        children: [
          Text(
            context.l10n.previewNote,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.inkFaint, fontSize: 13),
          ),
          TextButton(
            onPressed: () => _confirmRestore(context),
            child: Text(context.l10n.restoreSamples),
          ),
        ],
      ),
    );
  }
}
