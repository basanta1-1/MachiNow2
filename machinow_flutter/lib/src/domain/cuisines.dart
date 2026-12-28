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

/// The tag that says most about a shop: a dish before a cuisine, and curry last
/// among the dishes, since nearly every shop has it.
String signatureTag(List<String> cuisines) {
  const preference = ['Momo', 'Biryani', 'Tandoori', 'Thali', 'Dal bhat', 'Naan', 'Curry'];
  for (final tag in preference) {
    if (cuisines.contains(tag)) return tag;
  }
  return cuisines.firstOrNull ?? '';
}

/// Which drawing in assets/dishes/ stands for a shop: its special dish when the
/// name says what it is, or else its most telling tag. They are drawings, never
/// photos, so nobody takes one for the shop's own plate.
String dishPicture(List<String> cuisines, {String specialDish = ''}) {
  final special = specialDish.toLowerCase();
  for (final MapEntry(key: picture, value: words) in _pictureWords.entries) {
    if (words.any(special.contains)) return picture;
  }
  return switch (signatureTag(cuisines)) {
    'Momo' => 'momo',
    'Biryani' => 'biryani',
    'Tandoori' => 'tandoori',
    'Naan' => 'naan',
    'Curry' => 'curry',
    _ => 'thali',
  };
}

const _pictureWords = {
  'momo': ['momo', 'モモ'],
  'biryani': ['biryani', 'biriyani', 'ビリヤニ'],
  'naan': ['naan', 'nan', 'ナン'],
  'tandoori': ['tandoori', 'tikka', 'kebab', 'タンドリ', 'ティッカ'],
  'thali': ['thali', 'dal bhat', 'dhal bhat', 'set', 'ターリー', 'ダルバート', '定食', 'セット'],
  'curry': ['curry', 'masala', 'カレー', 'マサラ'],
};
