/// The dishes and styles a restaurant can tag itself with. A fixed list keeps
/// search and filter chips consistent (free text would give "curry", "Curry ",
/// "カレー"...).
const cuisineTags = [
  'Nepali',
  'Indian',
  'Curry',
  'Momo',
  'Biryani',
  'Dal bhat',
  'Thali',
  'Naan',
  'Tandoori',
  'Vegetarian',
  'Halal',
];

/// Filter chips on the customer screen, in order.
const featuredCuisineFilters = [
  'Curry',
  'Momo',
  'Biryani',
  'Halal',
  'Vegetarian',
  'Nepali',
  'Indian',
];

/// "¥", "¥¥", "¥¥¥" for price levels 1-3; empty when not given.
String priceLabel(int level) => level <= 0 ? '' : '¥' * level;

const priceDescriptions = {1: 'Under ¥1,000', 2: '¥1,000–2,000', 3: 'Over ¥2,000'};
