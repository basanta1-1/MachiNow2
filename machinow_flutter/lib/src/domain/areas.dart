/// Tokyo-area places owners pick from when they type their shop's area.
/// Owners can still type any other place.
typedef AreaName = ({String en, String ja, String kana});

const knownAreas = <AreaName>[
  // The 23 wards.
  (en: 'Adachi', ja: '足立', kana: 'あだち'),
  (en: 'Arakawa', ja: '荒川', kana: 'あらかわ'),
  (en: 'Bunkyo', ja: '文京', kana: 'ぶんきょう'),
  (en: 'Chiyoda', ja: '千代田', kana: 'ちよだ'),
  (en: 'Chuo', ja: '中央', kana: 'ちゅうおう'),
  (en: 'Edogawa', ja: '江戸川', kana: 'えどがわ'),
  (en: 'Itabashi', ja: '板橋', kana: 'いたばし'),
  (en: 'Katsushika', ja: '葛飾', kana: 'かつしか'),
  (en: 'Kita', ja: '北区', kana: 'きた'),
  (en: 'Koto', ja: '江東', kana: 'こうとう'),
  (en: 'Meguro', ja: '目黒', kana: 'めぐろ'),
  (en: 'Minato', ja: '港区', kana: 'みなと'),
  (en: 'Nakano', ja: '中野', kana: 'なかの'),
  (en: 'Nerima', ja: '練馬', kana: 'ねりま'),
  (en: 'Ota', ja: '大田', kana: 'おおた'),
  (en: 'Setagaya', ja: '世田谷', kana: 'せたがや'),
  (en: 'Shibuya', ja: '渋谷', kana: 'しぶや'),
  (en: 'Shinagawa', ja: '品川', kana: 'しながわ'),
  (en: 'Shinjuku', ja: '新宿', kana: 'しんじゅく'),
  (en: 'Suginami', ja: '杉並', kana: 'すぎなみ'),
  (en: 'Sumida', ja: '墨田', kana: 'すみだ'),
  (en: 'Taito', ja: '台東', kana: 'たいとう'),
  (en: 'Toshima', ja: '豊島', kana: 'としま'),
  // Neighborhoods and stations people search by.
  (en: 'Akabane', ja: '赤羽', kana: 'あかばね'),
  (en: 'Akihabara', ja: '秋葉原', kana: 'あきはばら'),
  (en: 'Asagaya', ja: '阿佐ヶ谷', kana: 'あさがや'),
  (en: 'Asakusa', ja: '浅草', kana: 'あさくさ'),
  (en: 'Ebisu', ja: '恵比寿', kana: 'えびす'),
  (en: 'Gotanda', ja: '五反田', kana: 'ごたんだ'),
  (en: 'Ginza', ja: '銀座', kana: 'ぎんざ'),
  (en: 'Iidabashi', ja: '飯田橋', kana: 'いいだばし'),
  (en: 'Ikebukuro', ja: '池袋', kana: 'いけぶくろ'),
  (en: 'Kagurazaka', ja: '神楽坂', kana: 'かぐらざか'),
  (en: 'Kamata', ja: '蒲田', kana: 'かまた'),
  (en: 'Kanda', ja: '神田', kana: 'かんだ'),
  (en: 'Kasai', ja: '葛西', kana: 'かさい'),
  (en: 'Kichijoji', ja: '吉祥寺', kana: 'きちじょうじ'),
  (en: 'Kinshicho', ja: '錦糸町', kana: 'きんしちょう'),
  (en: 'Kita-Senju', ja: '北千住', kana: 'きたせんじゅ'),
  (en: 'Koenji', ja: '高円寺', kana: 'こうえんじ'),
  (en: 'Nippori', ja: '日暮里', kana: 'にっぽり'),
  (en: 'Narimasu', ja: '成増', kana: 'なります'),
  (en: 'Nishi-Kasai', ja: '西葛西', kana: 'にしかさい'),
  (en: 'Ochanomizu', ja: '御茶ノ水', kana: 'おちゃのみず'),
  (en: 'Ogikubo', ja: '荻窪', kana: 'おぎくぼ'),
  (en: 'Okubo', ja: '大久保', kana: 'おおくぼ'),
  (en: 'Oyama', ja: '大山', kana: 'おおやま'),
  (en: 'Roppongi', ja: '六本木', kana: 'ろっぽんぎ'),
  (en: 'Sangenjaya', ja: '三軒茶屋', kana: 'さんげんぢゃや'),
  (en: 'Shimbashi', ja: '新橋', kana: 'しんばし'),
  (en: 'Shimokitazawa', ja: '下北沢', kana: 'しもきたざわ'),
  (en: 'Shin-Okubo', ja: '新大久保', kana: 'しんおおくぼ'),
  (en: 'Takadanobaba', ja: '高田馬場', kana: 'たかだのばば'),
  (en: 'Tamachi', ja: '田町', kana: 'たまち'),
  (en: 'Tokyo Station', ja: '東京駅', kana: 'とうきょうえき'),
  (en: 'Ueno', ja: '上野', kana: 'うえの'),
  (en: 'Yurakucho', ja: '有楽町', kana: 'ゆうらくちょう'),
  // Tama area and neighboring cities.
  (en: 'Chofu', ja: '調布', kana: 'ちょうふ'),
  (en: 'Fuchu', ja: '府中', kana: 'ふちゅう'),
  (en: 'Hachioji', ja: '八王子', kana: 'はちおうじ'),
  (en: 'Machida', ja: '町田', kana: 'まちだ'),
  (en: 'Mitaka', ja: '三鷹', kana: 'みたか'),
  (en: 'Tachikawa', ja: '立川', kana: 'たちかわ'),
  (en: 'Chiba', ja: '千葉', kana: 'ちば'),
  (en: 'Funabashi', ja: '船橋', kana: 'ふなばし'),
  (en: 'Kawaguchi', ja: '川口', kana: 'かわぐち'),
  (en: 'Kawasaki', ja: '川崎', kana: 'かわさき'),
  (en: 'Omiya', ja: '大宮', kana: 'おおみや'),
  (en: 'Warabi', ja: '蕨', kana: 'わらび'),
  (en: 'Yokohama', ja: '横浜', kana: 'よこはま'),
];

String _fold(String s) => s.toLowerCase().replaceAll(RegExp(r'[\s\-ー・]'), '');

/// Areas whose English name, Japanese name or reading starts with [typed]
/// (case, spaces and dashes ignored). Starts-with matches in the English name
/// come first. Empty when nothing is typed.
List<AreaName> suggestAreas(String typed, {int limit = 6}) {
  final q = _fold(typed);
  if (q.isEmpty) return const [];
  bool starts(AreaName a) =>
      _fold(a.en).startsWith(q) || a.ja.startsWith(q) || a.kana.startsWith(q);
  bool contains(AreaName a) => _fold(a.en).contains(q) || a.ja.contains(q);
  final first = knownAreas.where(starts).toList()..sort((a, b) => a.en.compareTo(b.en));
  final rest = q.length < 3
      ? const <AreaName>[]
      : knownAreas.where((a) => !starts(a) && contains(a));
  return [...first, ...rest].take(limit).toList();
}
