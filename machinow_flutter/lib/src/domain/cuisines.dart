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
  'Set meals',
  'Naan',
  'Tandoori',
  'Vegetarian',
  'Halal',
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
  'Set meals': 'セット・定食',
  'Naan': 'ナン',
  'Tandoori': 'タンドリー',
  'Vegetarian': 'ベジタリアン',
  'Halal': 'ハラール',
};

/// Emoji per cuisine, for chips and for restaurants that haven't added a photo
/// yet. The emoji are bundled in the app font.
const _cuisineEmoji = {
  'Curry': '🍛',
  'Indian': '🍛',
  'Nepali': '🏔',
  'Momo': '🥟',
  'Biryani': '🍚',
  'Dal bhat': '🍲',
  'Thali': '🍱',
  'Set meals': '🍱',
  'Naan': '🫓',
  'Tandoori': '🍗',
  'Vegetarian': '🥗',
  'Halal': '🥙',
};

String cuisineEmoji(String tag) => _cuisineEmoji[tag] ?? '🍽';

/// The tag that says most about a shop: a dish before a cuisine.
String signatureTag(List<String> cuisines) {
  const preference = ['Momo', 'Biryani', 'Curry', 'Tandoori', 'Thali', 'Dal bhat', 'Naan'];
  for (final tag in preference) {
    if (cuisines.contains(tag)) return tag;
  }
  return cuisines.firstOrNull ?? '';
}

/// The emoji on a restaurant's cover.
String restaurantEmoji(List<String> cuisines) => cuisineEmoji(signatureTag(cuisines));
