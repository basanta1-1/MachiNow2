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

const priceLevels = [1, 2, 3];

/// Japanese names, used on screen and in search (so "カレー" finds curry).
const cuisineNamesJa = {
  'Nepali': 'ネパール料理',
  'Indian': 'インド料理',
  'Curry': 'カレー',
  'Momo': 'モモ',
  'Biryani': 'ビリヤニ',
  'Dal bhat': 'ダルバート',
  'Thali': 'ターリー',
  'Naan': 'ナン',
  'Tandoori': 'タンドリー',
  'Vegetarian': 'ベジタリアン',
  'Halal': 'ハラール',
};
