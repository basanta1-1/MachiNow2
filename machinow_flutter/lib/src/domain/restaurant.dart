import 'dart:math' as math;

import 'cuisines.dart';
import 'shop_time.dart';

/// What staff pick with one tap in quick mode.
enum QuickLevel { seatsFree, gettingBusy, full }

/// What a customer sees. Worked out from the restaurant's own data; never typed
/// in by a customer.
enum LiveStatus { seatsFree, normal, busy, full, closed, outdated, noLiveData }

/// Can someone eat there now? Only what the shop confirmed lately counts;
/// anything older, closed or missing is [unsure].
enum Answer { free, busy, unsure }

/// Where a shop is in MachiNow's check that it is real.
enum ReviewStatus { pending, approved, rejected }

/// One restaurant and how busy it is right now.
///
/// Immutable: every change returns a new copy. That makes undo trivial and
/// keeps screens from changing data behind each other's backs.
///
/// Only the restaurant's own staff change the live numbers. Customers can only
/// look, since a fake "Full" could cost a shop real customers.
class Restaurant {
  const Restaurant({
    required this.id,
    required this.name,
    required this.area,
    required this.latitude,
    required this.longitude,
    this.cuisines = const [],
    this.hasJoined = true,
    this.isOpen = true,
    this.updatedAt,
    this.level = QuickLevel.seatsFree,
    this.countsSeats = false,
    this.seats = 0,
    this.seatsTaken = 0,
    this.peopleWaiting = 0,
    this.waitMinutes = 0,
    this.busyHours = const [],
    this.priceLevel = 0,
    this.isVerified = false,
    this.review = ReviewStatus.approved,
    this.phone = '',
    this.mapsUrl = '',
    this.createdAt,
    this.specialDish = '',
    this.permitNumber = '',
    this.address = '',
    this.openHours = const [],
    this.closedDays = const [],
    this.menu = '',
    this.showPhone = false,
    this.isDemo = false,
  });

  /// Without a fresh update for this long, the status is hidden as outdated.
  /// Seats turn over in less than that, so an older status says nothing.
  static const outdatedAfter = Duration(minutes: 90);

  /// How far ahead of this phone's clock an update may lie. Beyond it, the
  /// clock that stamped it was wrong and nobody knows how old it is.
  static const _clockSlack = Duration(minutes: 5);

  /// Count mode thresholds (share of seats taken).
  static const busyShare = 0.8;
  static const normalShare = 0.4;

  static const maxSeats = 500;
  static const maxNameLength = 60;
  static const maxAreaLength = 40;

  final String id;
  final String name;
  final String area;
  final List<String> cuisines;
  final double latitude;
  final double longitude;

  /// False for places that have not signed up: they show "No live data".
  final bool hasJoined;
  final bool isOpen;
  final DateTime? updatedAt;

  // Quick mode
  final QuickLevel level;

  // Optional exact counts, used only when [countsSeats] is on.
  final bool countsSeats;
  final int seats;
  final int seatsTaken;
  final int peopleWaiting;

  /// Wait time staff tell customers. 0 = not posted.
  final int waitMinutes;

  /// Hours of the day (0-23) that are usually busy. 12 means 12:00-13:00.
  final List<int> busyHours;

  /// 1 = ¥ (under ¥1,000), 2 = ¥¥ (¥1,000–2,000), 3 = ¥¥¥ (over ¥2,000).
  /// 0 = not given.
  final int priceLevel;

  /// Set by MachiNow after checking the restaurant is real and the person
  /// posting works there. Never set by the restaurant itself.
  final bool isVerified;

  /// Only approved shops are shown to customers. Shops created by owners
  /// start as pending until an admin checks them.
  final ReviewStatus review;

  /// The shop's phone number and its Google Maps listing, given at sign-up so
  /// an admin can check the shop is real. Customers' copies have the number
  /// only when [showPhone] is on.
  final String phone;
  final String mapsUrl;

  /// When the shop signed up; orders the admin's review queue.
  final DateTime? createdAt;

  /// The dish the shop is known for, typed by the owner ("Jhol momo").
  final String specialDish;

  /// Food business permit number (飲食店営業許可番号). Only the admin sees it.
  final String permitNumber;

  /// Street address, shown on the shop's page.
  final String address;

  /// Opening times in minutes after midnight, as [open, close] or, with an
  /// afternoon break, [open, break starts, break ends, close]. Closing after
  /// midnight goes past 24:00 (1:30 is 25 * 60 + 30). Empty when not given.
  final List<int> openHours;

  /// Weekdays the shop is closed, 1 = Monday to 7 = Sunday.
  final List<int> closedDays;

  /// A short menu, one dish per line with its price ("Chicken momo ¥800").
  final String menu;

  /// The owner agreed to show [phone] to customers.
  final bool showPhone;

  /// Made-up shop used to show the app. Only the admin can set it.
  final bool isDemo;

  static const maxAddressLength = 120;
  static const maxMenuLength = 500;
  static const maxMenuLines = 12;
  static const latestClosing = 30 * 60;
  static const lateNightFrom = 23 * 60;

  static const maxSpecialDishLength = 40;
  static const maxPermitLength = 30;

  static const maxPriceLevel = 3;
  static const maxPhoneLength = 20;
  static const maxMapsUrlLength = 300;

  /// Last closing time is 23:00 or later.
  bool get isOpenLate => openHours.isNotEmpty && openHours.last >= lateNightFrom;

  List<String> get menuLines => [
    for (final line in menu.split('\n'))
      if (line.trim().isNotEmpty) line.trim(),
  ];

  bool get isApproved => review == ReviewStatus.approved;

  int get seatsOpen => math.max(0, seats - seatsTaken);

  bool isOutdated(DateTime now) {
    final last = updatedAt;
    if (last == null) return true;
    final age = now.difference(last);
    return age > outdatedAfter || age < -_clockSlack;
  }

  LiveStatus statusAt(DateTime now) {
    if (!hasJoined) return LiveStatus.noLiveData;
    if (!isOpen || !isWithinHours(now)) return LiveStatus.closed;
    if (isOutdated(now)) return LiveStatus.outdated;
    return countsSeats ? _countedStatus() : _quickStatus();
  }

  /// False when the shop's own opening hours say it is closed at [now]. A shop
  /// that gave no hours is only closed on its closed days.
  bool isWithinHours(DateTime now) {
    final at = shopTime(now);
    final minutes = at.hour * 60 + at.minute;
    bool closedOn(int weekday) => closedDays.contains(weekday);
    if (openHours.isEmpty) return !closedOn(at.weekday);
    final yesterday = at.weekday == DateTime.monday ? DateTime.sunday : at.weekday - 1;
    return !closedOn(at.weekday) && _servesAt(minutes) ||
        // After midnight, last night's hours may still be running.
        !closedOn(yesterday) && _servesAt(minutes + _dayMinutes);
  }

  /// Open as far as anyone can tell: its staff said so lately, or its posted
  /// hours do.
  bool isSurelyOpen(DateTime now) => switch (statusAt(now)) {
    LiveStatus.closed || LiveStatus.noLiveData => false,
    LiveStatus.outdated => openHours.isNotEmpty,
    _ => true,
  };

  /// Someone walking in now gets a seat, as far as the shop has said: "Seats
  /// free", or counted seats that nobody is waiting for.
  bool hasSeatsNow(DateTime now) => switch (statusAt(now)) {
    LiveStatus.seatsFree => true,
    LiveStatus.normal || LiveStatus.busy => countsSeats && canSitNow,
    _ => false,
  };

  /// How long a status counts as confirmed. Older ones are still shown, but
  /// say that they may have changed.
  static const confirmedFor = Duration(minutes: 30);

  bool isConfirmed(DateTime now) => !isOutdated(now) && now.difference(updatedAt!) <= confirmedFor;

  Answer answerAt(DateTime now) {
    final live = switch (statusAt(now)) {
      LiveStatus.seatsFree || LiveStatus.normal || LiveStatus.busy || LiveStatus.full => true,
      LiveStatus.closed || LiveStatus.outdated || LiveStatus.noLiveData => false,
    };
    if (!live || !isConfirmed(now)) return Answer.unsure;
    return hasSeatsNow(now) ? Answer.free : Answer.busy;
  }

  static const _dayMinutes = 24 * 60;

  bool _servesAt(int minutes) {
    for (var i = 0; i + 1 < openHours.length; i += 2) {
      if (minutes >= openHours[i] && minutes < openHours[i + 1]) return true;
    }
    return false;
  }

  /// When the posted hours running now end, in minutes after midnight, or null
  /// outside them.
  int? closesAt(DateTime now) {
    if (openHours.isEmpty || !isWithinHours(now)) return null;
    final at = shopTime(now);
    final minutes = at.hour * 60 + at.minute;
    for (final m in [minutes, minutes + _dayMinutes]) {
      for (var i = 0; i + 1 < openHours.length; i += 2) {
        if (m >= openHours[i] && m < openHours[i + 1]) return openHours[i + 1];
      }
    }
    return null;
  }

  /// How long the shop stays open, or null when it is closed or gave no hours.
  Duration? openFor(DateTime now) {
    final closes = closesAt(now);
    if (closes == null) return null;
    final at = shopTime(now);
    // Closing times past midnight count on from the day before.
    return Duration(minutes: (closes - at.hour * 60 - at.minute) % _dayMinutes);
  }

  /// The next time the posted hours start, in minutes after midnight, or null
  /// when the shop gave no hours or never opens.
  ({int minutes, int daysAhead})? nextOpening(DateTime now) {
    final at = shopTime(now);
    final minutes = at.hour * 60 + at.minute;
    for (var day = 0; day <= 7; day++) {
      if (closedDays.contains((at.weekday - 1 + day) % 7 + 1)) continue;
      for (var i = 0; i + 1 < openHours.length; i += 2) {
        if (day > 0 || openHours[i] > minutes) return (minutes: openHours[i], daysAhead: day);
      }
    }
    return null;
  }

  LiveStatus _quickStatus() => switch (level) {
    QuickLevel.full => LiveStatus.full,
    QuickLevel.gettingBusy => LiveStatus.busy,
    QuickLevel.seatsFree => LiveStatus.seatsFree,
  };

  LiveStatus _countedStatus() {
    if (seats > 0 && seatsTaken >= seats) return LiveStatus.full;
    if (peopleWaiting > 0) return LiveStatus.busy;
    // Counting without a number of seats says nothing about free ones.
    if (seats <= 0) return LiveStatus.busy;
    final share = seatsTaken / seats;
    if (share >= busyShare) return LiveStatus.busy;
    if (share >= normalShare) return LiveStatus.normal;
    return LiveStatus.seatsFree;
  }

  /// True when customers can sit down right away.
  bool get canSitNow =>
      countsSeats ? seatsOpen > 0 && peopleWaiting == 0 : level == QuickLevel.seatsFree;

  /// True when customers can't sit right away and staff haven't posted a wait.
  bool get waitNotPosted => isOpen && !canSitNow && waitMinutes <= 0;

  // Staff actions

  /// Quick button. Going back to "Seats free" also clears the wait time.
  Restaurant withLevel(QuickLevel next) =>
      copyWith(level: next, waitMinutes: next == QuickLevel.seatsFree ? 0 : waitMinutes);

  Restaurant withSeatsTakenChangedBy(int delta) =>
      copyWith(seatsTaken: (seatsTaken + delta).clamp(0, seats))._clearWaitIfSeatsFree();

  Restaurant withPeopleWaitingChangedBy(int delta) =>
      copyWith(peopleWaiting: math.max(0, peopleWaiting + delta))._clearWaitIfSeatsFree();

  /// Same rule as tapping "Seats free": once people can sit right away, an old
  /// wait time is cleared so it can't come back unseen at the next rush.
  Restaurant _clearWaitIfSeatsFree() => canSitNow ? copyWith(waitMinutes: 0) : this;

  Restaurant withWaitMinutes(int minutes) => copyWith(waitMinutes: math.max(0, minutes));

  /// Switches between quick buttons and exact counts. The new mode starts
  /// from what staff last told customers, as closely as counts allow:
  /// - Full <-> every seat taken.
  /// - Getting busy -> 80% of seats taken, never all of them, so it does not
  ///   jump to Full. Restaurants with 4 seats or fewer show Normal until staff
  ///   add people waiting.
  /// - Counts -> quick: Normal and Seats free both become "Seats free", since
  ///   customers can sit right away in both.
  Restaurant withCountMode(bool on) {
    if (on == countsSeats || seats <= 0) return this;
    if (on) {
      final taken = switch (level) {
        QuickLevel.full => seats,
        QuickLevel.gettingBusy => math.min(
          seats - 1,
          math.max(seatsTaken, (seats * busyShare).ceil()),
        ),
        QuickLevel.seatsFree => math.min(seatsTaken, seats - 1),
      };
      final waiting = level == QuickLevel.seatsFree ? 0 : peopleWaiting;
      return copyWith(countsSeats: true, seatsTaken: taken, peopleWaiting: waiting);
    }
    final nextLevel = switch (_countedStatus()) {
      LiveStatus.full => QuickLevel.full,
      LiveStatus.busy => QuickLevel.gettingBusy,
      _ => canSitNow ? QuickLevel.seatsFree : QuickLevel.gettingBusy,
    };
    return copyWith(countsSeats: false).withLevel(nextLevel);
  }

  /// Closing time: clear everything for tomorrow.
  Restaurant closed() => copyWith(
    isOpen: false,
    level: QuickLevel.seatsFree,
    seatsTaken: 0,
    peopleWaiting: 0,
    waitMinutes: 0,
  );

  Restaurant opened() => copyWith(isOpen: true);

  /// This shop with the staff tap that turned [before] into [after] taken
  /// back. Everything else (menu, review, a colleague's later tap on another
  /// field) stays as it is now.
  Restaurant withoutTap(Restaurant before, Restaurant after) {
    T? old<T>(T was, T became) => was == became ? null : was;
    return copyWith(
      isOpen: old(before.isOpen, after.isOpen),
      level: old(before.level, after.level),
      countsSeats: old(before.countsSeats, after.countsSeats),
      seatsTaken: old(before.seatsTaken, after.seatsTaken),
      peopleWaiting: old(before.peopleWaiting, after.peopleWaiting),
      waitMinutes: old(before.waitMinutes, after.waitMinutes),
    );
  }

  /// The saved fields that make up the live status. A staff tap states all of
  /// them, so what staff see after the tap is what customers get.
  static const liveFields = {
    'isOpen',
    'level',
    'countsSeats',
    'seatsTaken',
    'peopleWaiting',
    'waitMinutes',
  };

  /// True when both say the same about right now, whenever they were saved.
  bool hasSameStatusAs(Restaurant other) {
    final mine = toJson(), theirs = other.toJson();
    return liveFields.every((field) => mine[field] == theirs[field]);
  }

  /// This shop with some saved fields replaced; see [changesBetween].
  Restaurant withChanges(Map<String, Object?> changes) =>
      Restaurant.fromJson({...toJson(), ...changes});

  Restaurant touched(DateTime now) => copyWith(updatedAt: now);

  // Search and distance

  /// "momos" finds "momo", "curries" finds "curry".
  static String _singular(String word) {
    if (word.length > 4 && word.endsWith('ies')) return '${word.substring(0, word.length - 3)}y';
    if (word.length > 3 && word.endsWith('s')) return word.substring(0, word.length - 1);
    return word;
  }

  static const _ignoredSearchWords = {'restaurant', 'restaurants', 'food', 'near', 'me'};

  static Iterable<String> _searchWords(String query) => query
      .toLowerCase()
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty && !_ignoredSearchWords.contains(w));

  static bool _hasWord(String text, String word) =>
      text.contains(word) || text.contains(_singular(word));

  /// The cuisine tags a search hits, so the list can show why a shop matched.
  Set<String> tagsMatching(String query) {
    final words = _searchWords(query).toList();
    return {
      for (final c in cuisines)
        if (words.any((w) => _hasWord('$c ${cuisineNamesJa[c] ?? ''}'.toLowerCase(), w))) c,
    };
  }

  /// Every word of the search must appear in the name, cuisines or area.
  bool matchesSearch(String query) {
    final japanese = cuisines.map((c) => cuisineNamesJa[c] ?? '');
    final haystack = '$name ${cuisines.join(' ')} ${japanese.join(' ')} $area $specialDish'
        .toLowerCase();
    return _searchWords(query).every((w) => _hasWord(haystack, w));
  }

  double distanceMetersFrom(double fromLatitude, double fromLongitude) {
    const earthRadiusMeters = 6371000.0;
    double rad(double deg) => deg * math.pi / 180;
    final dLat = rad(latitude - fromLatitude);
    final dLng = rad(longitude - fromLongitude);
    final a =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(rad(fromLatitude)) * math.cos(rad(latitude)) * math.pow(math.sin(dLng / 2), 2);
    return 2 * earthRadiusMeters * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  // Copy and JSON

  Restaurant copyWith({
    String? name,
    String? area,
    List<String>? cuisines,
    double? latitude,
    double? longitude,
    bool? hasJoined,
    bool? isOpen,
    DateTime? updatedAt,
    QuickLevel? level,
    bool? countsSeats,
    int? seats,
    int? seatsTaken,
    int? peopleWaiting,
    int? waitMinutes,
    List<int>? busyHours,
    int? priceLevel,
    bool? isVerified,
    ReviewStatus? review,
    String? phone,
    String? mapsUrl,
    DateTime? createdAt,
    String? specialDish,
    String? permitNumber,
    String? address,
    List<int>? openHours,
    List<int>? closedDays,
    String? menu,
    bool? showPhone,
    bool? isDemo,
  }) {
    final nextSeats = seats ?? this.seats;
    return Restaurant(
      id: id,
      name: name ?? this.name,
      area: area ?? this.area,
      cuisines: List.unmodifiable(cuisines ?? this.cuisines),
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      hasJoined: hasJoined ?? this.hasJoined,
      isOpen: isOpen ?? this.isOpen,
      updatedAt: updatedAt ?? this.updatedAt,
      level: level ?? this.level,
      countsSeats: countsSeats ?? this.countsSeats,
      seats: nextSeats,
      seatsTaken: math.min(seatsTaken ?? this.seatsTaken, nextSeats),
      peopleWaiting: peopleWaiting ?? this.peopleWaiting,
      waitMinutes: waitMinutes ?? this.waitMinutes,
      busyHours: List.unmodifiable(busyHours ?? this.busyHours),
      priceLevel: (priceLevel ?? this.priceLevel).clamp(0, maxPriceLevel),
      isVerified: isVerified ?? this.isVerified,
      review: review ?? this.review,
      phone: phone ?? this.phone,
      mapsUrl: mapsUrl ?? this.mapsUrl,
      createdAt: createdAt ?? this.createdAt,
      specialDish: specialDish ?? this.specialDish,
      permitNumber: permitNumber ?? this.permitNumber,
      address: address ?? this.address,
      openHours: List.unmodifiable(openHours ?? this.openHours),
      closedDays: List.unmodifiable(closedDays ?? this.closedDays),
      menu: menu ?? this.menu,
      showPhone: showPhone ?? this.showPhone,
      isDemo: isDemo ?? this.isDemo,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'area': area,
    'cuisines': cuisines,
    'lat': latitude,
    'lng': longitude,
    'hasJoined': hasJoined,
    'isOpen': isOpen,
    'updatedAt': updatedAt?.millisecondsSinceEpoch,
    'level': level.name,
    'countsSeats': countsSeats,
    'seats': seats,
    'seatsTaken': seatsTaken,
    'peopleWaiting': peopleWaiting,
    'waitMinutes': waitMinutes,
    'busyHours': busyHours,
    'priceLevel': priceLevel,
    'isVerified': isVerified,
    'review': review.name,
    'phone': phone,
    'mapsUrl': mapsUrl,
    'createdAt': createdAt?.millisecondsSinceEpoch,
    'specialDish': specialDish,
    'permitNumber': permitNumber,
    // Left out when empty: servers with older rules refuse fields they don't
    // know, and a shop that doesn't use these must still be able to save.
    if (address.isNotEmpty) 'address': address,
    if (openHours.isNotEmpty) 'openHours': openHours,
    if (closedDays.isNotEmpty) 'closedDays': closedDays,
    if (menu.isNotEmpty) 'menu': menu,
    if (showPhone) 'showPhone': true,
    if (isDemo) 'isDemo': true,
  };

  /// Reads saved data defensively: anything missing or out of range falls back
  /// to a safe value instead of crashing the app.
  factory Restaurant.fromJson(Map<String, Object?> json) {
    int readInt(String key, {int min = 0, int max = 1 << 30}) {
      final value = json[key];
      return value is num && value.isFinite ? value.toInt().clamp(min, max) : min;
    }

    List<Object?> readList(String key) {
      final value = json[key];
      return value is List ? value : const [];
    }

    double readDouble(String key) {
      final value = json[key];
      return value is num && value.isFinite ? value.toDouble() : 0;
    }

    String readString(String key, int maxLength) {
      final value = json[key];
      final text = value is String ? value.trim() : '';
      return text.length > maxLength ? text.substring(0, maxLength) : text;
    }

    final id = json['id'];
    if (id is! String || id.isEmpty) {
      throw const FormatException('Restaurant without id');
    }
    final updatedAtMillis = json['updatedAt'];
    final seats = readInt('seats', max: maxSeats);
    return Restaurant(
      id: id,
      name: readString('name', maxNameLength),
      area: readString('area', maxAreaLength),
      cuisines: List.unmodifiable(readList('cuisines').whereType<String>()),
      latitude: readDouble('lat'),
      longitude: readDouble('lng'),
      hasJoined: json['hasJoined'] != false,
      isOpen: json['isOpen'] != false,
      updatedAt: updatedAtMillis is int
          ? DateTime.fromMillisecondsSinceEpoch(updatedAtMillis)
          : null,
      level: QuickLevel.values.asNameMap()[json['level']] ?? QuickLevel.seatsFree,
      countsSeats: json['countsSeats'] == true,
      seats: seats,
      seatsTaken: readInt('seatsTaken', max: seats),
      peopleWaiting: readInt('peopleWaiting', max: 9999),
      waitMinutes: readInt('waitMinutes', max: 24 * 60),
      priceLevel: readInt('priceLevel', max: maxPriceLevel),
      isVerified: json['isVerified'] == true,
      // Data saved before reviews existed was all visible, so it stays so;
      // an unreadable value is treated as not yet reviewed.
      review: json.containsKey('review')
          ? ReviewStatus.values.asNameMap()[json['review']] ?? ReviewStatus.pending
          : ReviewStatus.approved,
      phone: readString('phone', maxPhoneLength),
      // Older saves could cut a link mid-escape; never keep a broken one.
      mapsUrl: readString('mapsUrl', maxMapsUrlLength).replaceFirst(RegExp(r'%[0-9A-Fa-f]?$'), ''),
      createdAt: json['createdAt'] is int
          ? DateTime.fromMillisecondsSinceEpoch(json['createdAt']! as int)
          : null,
      specialDish: readString('specialDish', maxSpecialDishLength),
      permitNumber: readString('permitNumber', maxPermitLength),
      address: readString('address', maxAddressLength),
      openHours: switch (readList('openHours').whereType<int>().toList()) {
        final hours when isValidOpenHours(hours) => List.unmodifiable(hours),
        _ => const [],
      },
      closedDays: List.unmodifiable(
        readList('closedDays').whereType<int>().where((d) => d >= 1 && d <= 7).toSet().toList()
          ..sort(),
      ),
      menu: readString('menu', maxMenuLength),
      showPhone: json['showPhone'] == true,
      isDemo: json['isDemo'] == true,
      busyHours: List.unmodifiable(
        readList('busyHours').whereType<int>().where((h) => h >= 0 && h < 24).toSet(),
      ),
    );
  }
}

/// Empty, or 2 or 4 times that only go up and end by 6:00 the next morning.
bool isValidOpenHours(List<int> hours) {
  if (hours.isEmpty) return true;
  if (hours.length != 2 && hours.length != 4) return false;
  if (hours.first < 0 || hours.last > Restaurant.latestClosing) return false;
  for (var i = 1; i < hours.length; i++) {
    if (hours[i] <= hours[i - 1]) return false;
  }
  return true;
}

/// True when a followed restaurant has just freed up, so followers should be
/// told. Only a change *into* Seats free counts, so a restaurant that stays
/// free doesn't alert again on every update, however late the update comes.
bool becameSeatsFree(Restaurant? before, Restaurant after, DateTime now) {
  if (before == null || (before.isOutdated(now) && before.hasSameStatusAs(after))) return false;
  return !before.hasSeatsNow(now) && after.answerAt(now) == Answer.free;
}

/// Sort order for status: places you can sit at right away first.
int seatsFreeFirstRank(LiveStatus status) => switch (status) {
  LiveStatus.seatsFree => 0,
  LiveStatus.normal => 1,
  LiveStatus.busy => 2,
  LiveStatus.full => 3,
  LiveStatus.outdated => 4,
  LiveStatus.closed => 5,
  LiveStatus.noLiveData => 6,
};

/// A phone number someone can call: digits with optional +, spaces, dashes
/// or brackets, 9 to 15 digits (covers Japanese numbers like 03-1234-5678).
bool isValidPhone(String text) {
  final trimmed = text.trim();
  if (!RegExp(r'^\+?[0-9 ()\-]+$').hasMatch(trimmed)) return false;
  final digits = trimmed.replaceAll(RegExp(r'[^0-9]'), '').length;
  return digits >= 9 && digits <= 15;
}

/// Only Google Maps links are accepted, so the admin screen never opens an
/// arbitrary website.
bool isGoogleMapsLink(String text) {
  final uri = Uri.tryParse(text.trim());
  if (uri == null || uri.scheme != 'https') return false;
  final host = uri.host.toLowerCase();
  return host == 'maps.app.goo.gl' ||
      host == 'goo.gl' && uri.path.startsWith('/maps') ||
      (host == 'www.google.com' || host == 'google.com' || host == 'maps.google.com') &&
          (host == 'maps.google.com' || uri.path.startsWith('/maps'));
}

/// True if [text] looks like it holds a web link. Shop names and areas are
/// shown to customers and go into shared messages, so links are refused
/// there (a fake "shop" could otherwise spread a phishing link).
bool containsLink(String text) => RegExp(
  r'(https?:|www\.|://|\.(com|net|org|jp|xyz|io|app|ly)\b)',
  caseSensitive: false,
).hasMatch(text);

/// The fields that differ between two saved versions of a shop, plus the ones
/// in [always]. A null value means the field is gone (the owner emptied it).
Map<String, Object?> changesBetween(
  Map<String, Object?> before,
  Map<String, Object?> after, {
  Set<String> always = const {},
}) {
  bool same(Object? a, Object? b) => a is List && b is List ? a.join(',') == b.join(',') : a == b;
  return {
    for (final key in {...before.keys, ...after.keys})
      if (always.contains(key) || !same(before[key], after[key])) key: after[key],
  };
}

/// True when an edit changes what the admin checked (name, place, contact),
/// so an approved shop must be reviewed again.
bool changesCheckedDetails(Restaurant before, Restaurant after) =>
    before.name != after.name ||
    before.area != after.area ||
    before.address != after.address ||
    before.latitude != after.latitude ||
    before.longitude != after.longitude ||
    before.phone != after.phone ||
    before.mapsUrl != after.mapsUrl ||
    before.permitNumber != after.permitNumber;
