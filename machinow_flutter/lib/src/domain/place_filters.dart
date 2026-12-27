import 'restaurant.dart';

/// Filters of the same kind widen the list (Curry or Momo); different kinds
/// narrow it (Seats free and Curry). Diets always narrow: someone who picks
/// Halal and Vegetarian needs both.
enum FilterKind { live, open, saved, dish, diet, cuisine, price, hours }

/// The filters on Nearby, in order.
enum PlaceFilter {
  seatsFree(FilterKind.live),
  openNow(FilterKind.open),
  saved(FilterKind.saved),
  halal(FilterKind.diet, 'Halal'),
  vegetarian(FilterKind.diet, 'Vegetarian'),
  under1000(FilterKind.price),
  lateNight(FilterKind.hours),
  curry(FilterKind.dish, 'Curry'),
  momo(FilterKind.dish, 'Momo'),
  biryani(FilterKind.dish, 'Biryani'),
  setMeals(FilterKind.dish, 'Set meals'),
  nepali(FilterKind.cuisine, 'Nepali'),
  indian(FilterKind.cuisine, 'Indian');

  const PlaceFilter(this.kind, [this.tag]);

  final FilterKind kind;

  /// The cuisine tag this filter looks for, if it is about food.
  final String? tag;

  /// What a search replaces: "momo" typed while Curry is picked should not
  /// come back empty. Seats free, diet, price and hours stay on.
  bool get isFoodChoice => kind == FilterKind.dish || kind == FilterKind.cuisine;

  /// The tags on [r] that satisfy this filter. A thali is a set meal.
  Iterable<String> tagsOn(Restaurant r) =>
      r.cuisines.where((c) => c == tag || this == setMeals && c == 'Thali');

  bool matches(Restaurant r, {required DateTime now, required Set<String> savedIds}) =>
      switch (this) {
        seatsFree => r.hasSeatsNow(now),
        openNow => r.isSurelyOpen(now),
        saved => savedIds.contains(r.id),
        under1000 => r.priceLevel == 1,
        lateNight => r.isOpenLate,
        _ => tagsOn(r).isNotEmpty,
      };
}

bool matchesFilters(
  Restaurant r,
  Set<PlaceFilter> filters, {
  required DateTime now,
  required Set<String> savedIds,
}) {
  bool matches(PlaceFilter f) => f.matches(r, now: now, savedIds: savedIds);
  for (final kind in FilterKind.values) {
    final picked = filters.where((f) => f.kind == kind);
    if (picked.isEmpty) continue;
    if (!(kind == FilterKind.diet ? picked.every(matches) : picked.any(matches))) return false;
  }
  return true;
}

/// The tags that explain why [r] is in the list.
Set<String> matchedTags(Restaurant r, {required String query, required Set<PlaceFilter> filters}) =>
    {...r.tagsMatching(query), for (final f in filters) ...f.tagsOn(r)};
