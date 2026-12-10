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

/// Emoji and two cover colors per cuisine, for chips and for restaurants
/// that haven't added a photo yet. The emoji are bundled in the app font.
typedef CuisineLook = ({String emoji, int from, int to});

const _cuisineLooks = <String, CuisineLook>{
  'Curry': (emoji: '🍛', from: 0xFFFFB547, to: 0xFFE0562B),
  'Indian': (emoji: '🍛', from: 0xFFFF9A5A, to: 0xFFD93A5B),
  'Nepali': (emoji: '🏔', from: 0xFF7FB4FF, to: 0xFF5B5BD6),
  'Momo': (emoji: '🥟', from: 0xFFFFC9A8, to: 0xFFFF6F91),
  'Biryani': (emoji: '🍚', from: 0xFFFFD76A, to: 0xFFF08A24),
  'Dal bhat': (emoji: '🍲', from: 0xFFFFC46B, to: 0xFFC9542C),
  'Thali': (emoji: '🍱', from: 0xFFFFB36B, to: 0xFFB8452E),
  'Naan': (emoji: '🫓', from: 0xFFFFE0A3, to: 0xFFE39B4B),
  'Tandoori': (emoji: '🍗', from: 0xFFFF8A65, to: 0xFFC62828),
  'Vegetarian': (emoji: '🥗', from: 0xFFB5E86B, to: 0xFF2E9E5B),
  'Halal': (emoji: '🥙', from: 0xFF9BE0C8, to: 0xFF1F8A70),
};

const _defaultLook = (emoji: '🍽', from: 0xFFFFB547, to: 0xFFE0562B);

CuisineLook cuisineLook(String tag) => _cuisineLooks[tag] ?? _defaultLook;

/// The look of a restaurant's cover art: its most specific cuisine wins.
CuisineLook restaurantLook(List<String> cuisines) {
  const preference = [
    'Momo',
    'Biryani',
    'Curry',
    'Tandoori',
    'Thali',
    'Dal bhat',
    'Naan',
  ];
  for (final tag in preference) {
    if (cuisines.contains(tag)) return cuisineLook(tag);
  }
  return cuisines.isEmpty ? _defaultLook : cuisineLook(cuisines.first);
}
