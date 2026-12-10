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
];

/// Filter chips on the customer screen, in order.
const featuredCuisineFilters = ['Curry', 'Momo', 'Biryani', 'Nepali', 'Indian'];
