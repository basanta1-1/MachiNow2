// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTagPreview => 'TOKYO · PREVIEW';

  @override
  String seatAlert(String name) {
    return '$name has seats free now';
  }

  @override
  String get seatAlertView => 'View';

  @override
  String get searchHint => 'Search curry, momo, biryani, a name…';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get filterAll => 'All';

  @override
  String get filterSeatsFree => 'Seats free';

  @override
  String resultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count restaurants',
      one: '1 restaurant',
    );
    return '$_temp0';
  }

  @override
  String get sortTooltip => 'Sort';

  @override
  String get sortNearest => 'Nearest first';

  @override
  String get sortSeatsFree => 'Seats free first';

  @override
  String get useMyLocation => 'Use my location';

  @override
  String get noResultsTitle => 'No restaurants match';

  @override
  String get noResultsBody => 'Try another dish, or show everything again.';

  @override
  String get restoreTitle => 'Restore sample restaurants?';

  @override
  String get restoreBody =>
      'The made-up sample restaurants go back to how they started. Your own restaurant, if you set one up on this phone, is kept.';

  @override
  String get cancel => 'Cancel';

  @override
  String get restore => 'Restore';

  @override
  String get previewNote =>
      'Preview version: restaurants and numbers are samples.';

  @override
  String get restoreSamples => 'Restore sample restaurants';

  @override
  String updatedAgo(String ago) {
    return 'Updated $ago';
  }

  @override
  String get notJoinedShort => 'Hasn\'t joined yet';

  @override
  String get noLongerListed => 'This restaurant is no longer listed.';

  @override
  String get directions => 'Directions';

  @override
  String get notifyMe => 'Notify me';

  @override
  String willNotify(String name) {
    return 'While MachiNow is open, we\'ll tell you when $name has seats free.';
  }

  @override
  String get notJoinedLong =>
      'This restaurant hasn\'t joined MachiNow yet, so there are no live updates.';

  @override
  String get closedNow => 'Closed right now.';

  @override
  String get outdatedLong =>
      'Staff have not posted an update for a while, so we are not showing an old status.';

  @override
  String get rightNow => 'Right now';

  @override
  String get metricSeatsOpen => 'Seats open';

  @override
  String get metricWaiting => 'Waiting';

  @override
  String get metricWait => 'Wait';

  @override
  String get metricNone => 'None';

  @override
  String get metricAsk => 'Ask';

  @override
  String get usuallyBusy => 'Usually busy';

  @override
  String trustJoined(String ago) {
    return 'Only this restaurant\'s own staff can post its status. Last update $ago.';
  }

  @override
  String get trustNotJoined =>
      'Only a restaurant\'s own staff can post updates, so nobody can post fake ones.';

  @override
  String get countSeatsTitle => 'Count seats exactly';

  @override
  String get countSeatsSubtitle =>
      'Optional. Use − / + instead of the three buttons.';

  @override
  String get undo => 'Undo last tap';

  @override
  String get editSetup => 'Edit setup';

  @override
  String get welcomeTitle => 'Show customers you have seats';

  @override
  String get welcomeBody =>
      'Set up once, then a single tap tells nearby customers if you have seats free, are getting busy or are full.';

  @override
  String get welcomePoint1 =>
      'One tap to update, from any phone at the counter';

  @override
  String get welcomePoint2 => 'Only your staff can change your status';

  @override
  String get welcomePoint3 =>
      'Post a wait time so people know before they walk over';

  @override
  String get setUpRestaurant => 'Set up your restaurant';

  @override
  String get open => 'Open';

  @override
  String get closed => 'Closed';

  @override
  String get customersSee => 'Customers see ';

  @override
  String lastUpdate(String ago) {
    return 'Last update $ago';
  }

  @override
  String get notVerifiedNote =>
      'Customers will see your shop once MachiNow checks it is real, by phone or your Google Maps listing. This usually takes less than a day.';

  @override
  String get outdatedWarning =>
      'No update for over 3 hours, so customers see \"Not updated lately\". Tap a button below to go live again.';

  @override
  String get levelSeatsFree => 'Seats free';

  @override
  String get levelGettingBusy => 'Getting busy';

  @override
  String get levelFull => 'Full';

  @override
  String get howIsItNow => 'How is it right now?';

  @override
  String get exactCounts => 'Exact counts';

  @override
  String get seatsTaken => 'Seats taken';

  @override
  String get allSeatsTaken => 'All seats taken';

  @override
  String seatsOpenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seats open',
      one: '1 seat open',
    );
    return '$_temp0';
  }

  @override
  String get peopleWaiting => 'People waiting';

  @override
  String get countPeopleNotGroups => 'Count people, not groups';

  @override
  String minusOne(String label) {
    return '$label minus one';
  }

  @override
  String plusOne(String label) {
    return '$label plus one';
  }

  @override
  String get waitTimeOptional => 'Wait time (optional)';

  @override
  String get notSure => 'Not sure';

  @override
  String get liveNow => 'You\'re live on MachiNow';

  @override
  String get setupSaved => 'Setup saved';

  @override
  String get editSetupTitle => 'Edit setup';

  @override
  String get restaurantName => 'Restaurant name';

  @override
  String get enterName => 'Enter your restaurant\'s name';

  @override
  String get area => 'Area';

  @override
  String get areaHint => 'e.g. Shibuya';

  @override
  String get enterArea => 'Enter the area';

  @override
  String get numberOfSeats => 'Number of seats';

  @override
  String seatsRange(int max) {
    return 'Enter a number from 1 to $max';
  }

  @override
  String get pricePerPerson => 'Price per person';

  @override
  String get priceUnder1000 => 'Under ¥1,000';

  @override
  String get price1000to2000 => '¥1,000–2,000';

  @override
  String get priceOver2000 => 'Over ¥2,000';

  @override
  String get whatYouServe => 'What you serve';

  @override
  String get pickAtLeastOne => 'Pick at least one';

  @override
  String get usuallyBusyAt => 'Usually busy at';

  @override
  String get saveAndGoLive => 'Save and go live';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get location => 'Location';

  @override
  String get notPinned =>
      'Not pinned yet. Stand inside your restaurant and tap the button.';

  @override
  String get pinnedSample =>
      'Pinned at Shibuya Station (test spot). Customers will see the wrong distance.';

  @override
  String pinnedAt(String coords) {
    return 'Pinned at $coords';
  }

  @override
  String get pinMissing => 'Pin your restaurant so customers can find it';

  @override
  String get pinHere => 'Pin at my current location';

  @override
  String get pinAgain => 'Pin again here';

  @override
  String get openSettings => 'Open settings to allow location';

  @override
  String get useSampleSpot => 'Testing? Use Shibuya Station instead';

  @override
  String get locServiceOff =>
      'Location is turned off on this phone. Turn it on and try again.';

  @override
  String get locDenied =>
      'MachiNow needs location permission to pin your restaurant.';

  @override
  String get locDeniedForever => 'Location permission is blocked for MachiNow.';

  @override
  String get locUnavailable =>
      'Couldn\'t get a location. Try again near a window.';

  @override
  String get statusSeatsFree => 'Seats free';

  @override
  String get statusNormal => 'Normal';

  @override
  String get statusBusy => 'Busy';

  @override
  String get statusFull => 'Full';

  @override
  String get statusClosed => 'Closed';

  @override
  String get statusOutdated => 'Not updated lately';

  @override
  String get statusNoLiveData => 'No live data';

  @override
  String statusLabel(String status) {
    return 'Status: $status';
  }

  @override
  String badgeSeatsTakenOf(int seats, int taken) {
    return '$taken/$seats seats taken';
  }

  @override
  String get badgeSeatsAvailable => 'Seats available';

  @override
  String get badgeGettingBusy => 'Getting busy';

  @override
  String get badgeAllTaken => 'All seats taken';

  @override
  String get sentenceSeatsFree => 'Seats available now';

  @override
  String get sentenceGettingBusy => 'Getting busy, you may wait a little';

  @override
  String get sentenceFull => 'All seats taken right now';

  @override
  String sentenceAllSeatsTaken(int seats) {
    return 'All $seats seats taken';
  }

  @override
  String sentenceSeatsOpenOf(int count, int seats) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seats open of $seats',
      one: '1 seat open of $seats',
    );
    return '$_temp0';
  }

  @override
  String get askAtDoor => 'Ask at the door';

  @override
  String waitSuffix(String wait) {
    return '$wait wait';
  }

  @override
  String get noWait => 'No wait';

  @override
  String waitMinutes(int minutes) {
    return '~$minutes min';
  }

  @override
  String waitHours(int hours) {
    return '~$hours h';
  }

  @override
  String waitHoursMinutes(int hours, int minutes) {
    return '~$hours h $minutes min';
  }

  @override
  String get agoNever => 'never';

  @override
  String get agoJustNow => 'just now';

  @override
  String agoMinutes(int minutes) {
    return '${minutes}m ago';
  }

  @override
  String agoHours(int hours) {
    return '${hours}h ago';
  }

  @override
  String agoDays(int days) {
    return '${days}d ago';
  }

  @override
  String hintQuieterFrom(int hour) {
    return 'Usually quieter from $hour:00';
  }

  @override
  String hintGoNow(int hour) {
    return 'Gets busy at $hour:00, go now';
  }

  @override
  String get navExplore => 'Explore';

  @override
  String get navFeed => 'Feed';

  @override
  String get feedTitle => 'Feed';

  @override
  String get feedSubtitle => 'Today\'s specials and live seats near you';

  @override
  String get feedSeatsFreeNow => 'Seats free now';

  @override
  String get feedFromSaved => 'From your saved spots';

  @override
  String get feedNearby => 'Near you';

  @override
  String get feedEmptyTitle => 'Nothing posted yet';

  @override
  String get feedEmptyBody =>
      'The Feed is where restaurants post today\'s specials and deals. A place also shows up here for an hour when it gets seats free. Posts disappear after 24 hours.';

  @override
  String get feedSeatsFreeCaption => 'Seats free right now. Walk over!';

  @override
  String get feedLike => 'Like';

  @override
  String get postKindSpecial => 'Today\'s special';

  @override
  String get postKindOffer => 'Deal';

  @override
  String get postKindNewDish => 'New dish';

  @override
  String get postKindNews => 'News';

  @override
  String get postPanelTitle => 'Post to the Feed';

  @override
  String get postPanelBody =>
      'Share today\'s special or a deal. Nearby customers see it for 24 hours.';

  @override
  String get postPanelPending =>
      'Customers see your posts once your shop is approved.';

  @override
  String get postNew => 'New post';

  @override
  String postLimit(int count) {
    return 'Up to $count posts at a time. Delete one to post again.';
  }

  @override
  String get postHint => 'Butter chicken set ¥1,000, today only!';

  @override
  String get postAddPhoto => 'Add photo';

  @override
  String get postRemovePhoto => 'Remove photo';

  @override
  String get postSend => 'Post';

  @override
  String get postDelete => 'Delete post';

  @override
  String get postEmpty => 'Write something first.';

  @override
  String get postTooLong => 'Keep it to 140 characters.';

  @override
  String get postHasLink => 'Links aren\'t allowed in posts.';

  @override
  String get postNoShop => 'Set up your restaurant first.';

  @override
  String get postSent => 'Posted! Nearby customers can see it for 24 hours.';

  @override
  String postHoursLeft(int hours) {
    return '${hours}h left';
  }

  @override
  String get feedStories => 'Today\'s posts';

  @override
  String get storySeeShop => 'See restaurant';

  @override
  String get storyOpen => 'See today\'s posts';

  @override
  String get detailToday => 'Today';

  @override
  String get addPhoto => 'Add';

  @override
  String get changePhoto => 'Change';

  @override
  String get adminNoPermit => 'No permit number given';

  @override
  String get checkPhotosPrivate =>
      'Only the MachiNow team sees these photos. Both are needed before we can review your shop.';

  @override
  String get flagNone => 'No red flags';

  @override
  String get flagNoMapsLink => 'No Google Maps link';

  @override
  String get flagPinFar => 'Pin is far from the Maps place';

  @override
  String get flagShortLink => 'Short Maps link: open it to check the place';

  @override
  String get flagPhoneReused => 'Phone used by another shop';

  @override
  String get flagMobilePhone => 'Mobile number: call to check';

  @override
  String get flagNoPermit => 'No business permit';

  @override
  String get flagNoStorefront => 'No storefront photo';

  @override
  String get flagSameName => 'Same name as a shop nearby';

  @override
  String get insightsTitle => 'Your shop';

  @override
  String get insightsToday => 'Today';

  @override
  String get insightsWeek => '7 days';

  @override
  String get insightViews => 'Views';

  @override
  String get insightDirections => 'Directions';

  @override
  String get insightShares => 'Shares';

  @override
  String get insightSaves => 'Saves';

  @override
  String get insightsPreviewNote =>
      'Preview: counts taps on this phone. At launch you\'ll see everyone\'s.';

  @override
  String get permitNumber => 'Business permit number (optional)';

  @override
  String get permitHint =>
      'From your 飲食店営業許可証. Only the MachiNow team sees it.';

  @override
  String get permitInvalid => 'Just the number, please.';

  @override
  String get permitPhoto => 'Photo of your business permit';

  @override
  String get storefrontPhoto => 'Photo of your shop front';

  @override
  String get settingsHeaderStyle => 'Header style';

  @override
  String get styleSunset => 'Sunset';

  @override
  String get styleSakura => 'Sakura';

  @override
  String get styleMatcha => 'Matcha';

  @override
  String get styleIndigo => 'Indigo';

  @override
  String get styleMarigold => 'Marigold';

  @override
  String get shortLinkNote =>
      'Short links are checked by our team. For an exact pin, open your place in Google Maps on a computer and paste the long link.';

  @override
  String get useLinkPin => 'Use the pin from this link';

  @override
  String pinFarFromLink(int meters) {
    return 'Your pin is $meters m from your Google Maps place. Use the pin from the link, or pin again at the shop.';
  }

  @override
  String get specialDishLabel => 'Your special dish (optional)';

  @override
  String get specialDishHint => 'e.g. Jhol momo';

  @override
  String get specialDishInvalid => 'Just the dish name, please.';

  @override
  String knownFor(String dish) {
    return 'Known for $dish';
  }

  @override
  String get settingsHelp => 'Help';

  @override
  String get helpTitle => 'Help & FAQ';

  @override
  String get helpSubtitle => 'Answers to common questions';

  @override
  String get helpFaq => 'Common questions';

  @override
  String get helpStillStuck => 'Still stuck?';

  @override
  String get helpContactBody =>
      'Tell us what happened. We read every message and reply within a day if you leave a way to reach you.';

  @override
  String get helpReport => 'Report a problem';

  @override
  String get helpWhatHappened => 'What happened?';

  @override
  String get helpWhatHappenedHint =>
      'e.g. I tapped Full but customers still see Seats free';

  @override
  String get helpEmpty => 'Please write what happened.';

  @override
  String get helpContactLabel => 'Email or LINE ID (optional)';

  @override
  String get helpContactHelper =>
      'Only if you\'d like a reply. Only the MachiNow team sees it.';

  @override
  String helpAttached(String role) {
    return 'We\'ll attach the app version, your device type and that you use MachiNow as: $role. Nothing else.';
  }

  @override
  String get helpSend => 'Send';

  @override
  String get helpSent => 'Sent. Thank you!';

  @override
  String get helpTooLong => 'That\'s too long to send. Please shorten it.';

  @override
  String get topicBug => 'Something\'s broken';

  @override
  String get topicAccount => 'Sign-in / account';

  @override
  String get topicMyShop => 'My shop';

  @override
  String get topicIdea => 'Idea';

  @override
  String get topicOther => 'Other';

  @override
  String get inboxTitle => 'Messages from users';

  @override
  String get inboxEmpty => 'No messages yet.';

  @override
  String get tipShortcuts =>
      'Busy? Press and hold the MachiNow app icon to set Seats free, Getting busy or Full without opening this screen.';

  @override
  String get tipDismiss => 'Got it';

  @override
  String get faqCustomerQ1 => 'Is \"Seats free\" real-time?';

  @override
  String get faqCustomerA1 =>
      'Yes. Only the restaurant\'s own staff can change it, and each card shows when they last did. After 3 hours without an update it shows as outdated.';

  @override
  String get faqCustomerQ2 => 'How do I get told when a place frees up?';

  @override
  String get faqCustomerA2 =>
      'Open the restaurant and tap Notify me. While MachiNow is open, we show a message when it turns to Seats free. Alerts don\'t reach you when the app is closed yet. The heart only saves a place to your list.';

  @override
  String get faqCustomerQ3 => 'Do I need an account?';

  @override
  String get faqCustomerA3 =>
      'No. Browsing, saving, alerts and sharing all work without one. You\'ll only need one to reserve a seat, once that arrives.';

  @override
  String get faqCustomerQ4 => 'A shop looks fake or the info is wrong';

  @override
  String get faqCustomerA4 =>
      'Open the shop, tap ⋯ at the top and choose Report this shop. Our team checks every report.';

  @override
  String get faqCustomerQ5 => 'Why can\'t I find a shop?';

  @override
  String get faqCustomerA5 =>
      'Search by name, area, dish (e.g. momo) or cuisine. New shops appear after our team approves them. If it\'s still missing, invite it from the app!';

  @override
  String get faqOwnerQ1 => 'What\'s the fastest way to update?';

  @override
  String get faqOwnerA1 =>
      'One tap on Seats free, Getting busy or Full. Even faster: press and hold the MachiNow app icon and pick one, without opening the app.';

  @override
  String get faqOwnerQ2 => 'Why can\'t customers see my shop yet?';

  @override
  String get faqOwnerA2 =>
      'New shops are checked by our team first, usually within a day. We may call the number on your Google Maps listing. Adding your permit and a storefront photo makes it faster.';

  @override
  String get faqOwnerQ3 => 'How do I post today\'s special?';

  @override
  String get faqOwnerA3 =>
      'On your shop screen, under Post to the Feed, tap New post. Posts show to nearby customers for 24 hours. Up to 3 at a time.';

  @override
  String get faqOwnerQ4 => 'Who can change my shop\'s status?';

  @override
  String get faqOwnerA4 =>
      'Only people signed in to your shop\'s account. Customers can never change it.';

  @override
  String get faqOwnerQ5 => 'What do the numbers in Your shop mean?';

  @override
  String get faqOwnerA5 =>
      'Views: people who opened your page. Directions: people who asked for the way. Shares and saves: people who sent your shop to a friend or saved it.';

  @override
  String get navSaved => 'Saved';

  @override
  String get navSettings => 'Settings';

  @override
  String get heroHiAnon => 'Hey there 👋';

  @override
  String get heroTitle => 'Where are we eating?';

  @override
  String heroSeatsFree(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places nearby have seats free',
      one: '1 place nearby has seats free',
      zero: 'No seats free nearby right now',
    );
    return '$_temp0';
  }

  @override
  String get saveTooltip => 'Save';

  @override
  String get unsaveTooltip => 'Remove from saved';

  @override
  String get savedTitle => 'Saved spots';

  @override
  String get savedSubtitle =>
      'Places you hearted. For a seats-free alert, open one and tap Notify me.';

  @override
  String get savedEmptyTitle => 'Nothing saved yet';

  @override
  String get savedEmptyBody => 'Tap the heart on a restaurant to keep it here.';

  @override
  String get savedExplore => 'Find places';

  @override
  String get share => 'Share';

  @override
  String get shareCopied => 'Copied! Paste it in LINE, Messenger or anywhere.';

  @override
  String shareRestaurantText(
    String area,
    String link,
    String name,
    String status,
  ) {
    return '$name on MachiNow: $status right now ($area).\nDirections: $link';
  }

  @override
  String get inviteTitle => 'Not on MachiNow yet';

  @override
  String get inviteBody =>
      'Know the owner? Invite them, so everyone can see live seats before going.';

  @override
  String get inviteButton => 'Invite them';

  @override
  String inviteText(String name) {
    return 'Hi $name! Join MachiNow so hungry people nearby can see when you have seats free. It\'s free and takes 2 minutes.';
  }

  @override
  String get staffShareStatus => 'Share our status';

  @override
  String staffShareText(String link, String name, String status) {
    return '$name: $status right now! Come by 🍛\n$link';
  }

  @override
  String get photoAdd => 'Add a cover photo';

  @override
  String get photoChange => 'Change photo';

  @override
  String get photoRemove => 'Remove photo';

  @override
  String get photoHint =>
      'A bright photo of your food or shop front. It shows on your card.';

  @override
  String get photoTooBig => 'That photo is too big. Try another one.';

  @override
  String get photoFailed => 'Couldn\'t open that photo.';

  @override
  String get coverPhoto => 'Cover photo';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeSystem => 'Match phone';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsSeatAlerts => 'Seats-free alerts';

  @override
  String get settingsSeatAlertsBody =>
      'For restaurants where you tapped Notify me, while MachiNow is open.';

  @override
  String get settingsLocation => 'Location';

  @override
  String get settingsLocationOn => 'Using your location';

  @override
  String get settingsLocationOff => 'Using Shibuya Station';

  @override
  String get settingsPrivacy => 'Privacy';

  @override
  String get settingsWhatWeStore => 'What we store';

  @override
  String get settingsWhatWeStoreBody =>
      'No account needed. Everything stays on this phone: saved restaurants and settings. Your location is only used to measure distance. It is never saved or sent.';

  @override
  String get settingsDeleteData => 'Delete my data';

  @override
  String get deleteDataTitle => 'Delete your data?';

  @override
  String get deleteDataBody =>
      'This removes your saved restaurants and settings from this phone. Your restaurant, if you run one, stays.';

  @override
  String get delete => 'Delete';

  @override
  String get dataDeleted => 'Your data was deleted';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsVersion => 'Version';

  @override
  String get settingsLicenses => 'Open-source licenses';

  @override
  String get settingsTellFriend => 'Tell a friend about MachiNow';

  @override
  String get tellFriendText =>
      'I use MachiNow to see which restaurants nearby have seats free right now. Try it!';

  @override
  String get settingsSamples => 'Sample restaurants';

  @override
  String get pendingReview => 'Pending review';

  @override
  String get reportShop => 'Report this shop';

  @override
  String get reportTitle => 'What\'s wrong?';

  @override
  String get reportFake => 'It\'s fake or doesn\'t exist';

  @override
  String get reportWrongPlace => 'Wrong location or details';

  @override
  String get reportWrongStatus => 'Seat status is often wrong';

  @override
  String get reportOther => 'Something else';

  @override
  String get reportSend => 'Send report';

  @override
  String get reportThanks => 'Thanks. We\'ll check this shop.';

  @override
  String get reportAlready => 'You already reported this shop.';

  @override
  String get reportPrivate =>
      'Reports are anonymous. The shop never sees who sent one.';

  @override
  String get reportNoteRequired => 'Tell us what\'s wrong';

  @override
  String get reportNoteOptional => 'Add details (optional)';

  @override
  String get reportNoteHint =>
      'For example: it closed last month, or the photos are from another shop';

  @override
  String get reportNoteMissing => 'Please tell us what\'s wrong.';

  @override
  String get reportNoteTooLong => 'Please keep it under 300 characters.';

  @override
  String get reportNoteHasLink =>
      'Please remove links. Describe the problem in words.';

  @override
  String get modWarnOwner => 'Warn the owner';

  @override
  String get modWarnHelp =>
      'The owner sees this at the top of their shop screen until they tap Got it.';

  @override
  String get modWarnLabel => 'Message to the owner';

  @override
  String get modWarnEmpty => 'Write a message for the owner.';

  @override
  String get modWarnSend => 'Send warning';

  @override
  String get modWarnSent => 'Warning sent to the owner.';

  @override
  String get modHide => 'Hide from customers';

  @override
  String modHideTitle(String name) {
    return 'Hide $name?';
  }

  @override
  String get modHideBody =>
      'Customers won\'t see this shop until you approve it again in Shop review.';

  @override
  String get modHidden => 'Shop hidden. It\'s back in Shop review.';

  @override
  String get modHiddenTag => 'Hidden';

  @override
  String get modDismiss => 'Shop is fine: dismiss reports';

  @override
  String get modDismissed => 'Reports dismissed.';

  @override
  String get modDelete => 'Delete shop';

  @override
  String modDeleteTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get modDeleteBody =>
      'The shop, its photo, reports and warnings are removed for good. This can\'t be undone.';

  @override
  String get modDeleted => 'Shop deleted.';

  @override
  String modReportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reports',
      one: '1 report',
    );
    return '$_temp0';
  }

  @override
  String modReportsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reports',
      one: '1 report',
    );
    return '$_temp0';
  }

  @override
  String modWarnedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Warned $count times',
      one: 'Warned once',
    );
    return '$_temp0';
  }

  @override
  String get modWarningSeen => 'Seen';

  @override
  String get modWarningUnseen => 'Not seen yet';

  @override
  String get modSuggestFake =>
      'Customers told us your shop may not be real or may have closed. Please check your details are correct, or your shop may be removed from MachiNow.';

  @override
  String get modSuggestWrongPlace =>
      'Customers told us your location or details are wrong. Please fix them in your shop settings.';

  @override
  String get modSuggestWrongStatus =>
      'Customers told us your seat status is often wrong. Please keep it up to date so people aren\'t turned away.';

  @override
  String get modSuggestOther =>
      'We received reports about your shop. Please check your details and service. Repeated reports may lead to your shop being hidden.';

  @override
  String get ownerWarningTitle => 'Message from the MachiNow team';

  @override
  String get ownerWarningHelp =>
      'Questions? Write to us from Help > Report a problem.';

  @override
  String get ownerWarningOk => 'Got it';

  @override
  String get setupMissing =>
      'Some required details are missing. Check the fields marked in red.';

  @override
  String get photoRequired => 'Required';

  @override
  String get photoRequiredMissing => 'Required: add a photo to send for review';

  @override
  String get postNeedsPhoto =>
      'Add a photo to post. Every post on the Feed has one.';

  @override
  String get postPhotoRequired => 'Required';

  @override
  String get moreOptions => 'More';

  @override
  String get welcomeHeadline =>
      'Live seats at Nepali and Indian spots near you';

  @override
  String get roleHungry => 'I\'m hungry';

  @override
  String get roleHungryBody => 'Find a place with seats free now';

  @override
  String get roleOwner => 'I run a restaurant';

  @override
  String get roleOwnerBody => 'Tell nearby customers you have seats';

  @override
  String get roleSwitchLater => 'You can switch any time in Settings.';

  @override
  String get settingsRole => 'Using MachiNow as';

  @override
  String get roleCustomerName => 'Customer';

  @override
  String get roleOwnerName => 'Restaurant owner';

  @override
  String get switchToOwner => 'Switch to restaurant owner';

  @override
  String get switchToCustomer => 'Switch to customer';

  @override
  String get ownerHomeTitle => 'MachiNow for restaurants';

  @override
  String get verifyPanelTitle => 'So we can check you\'re real';

  @override
  String get verifyPanelBody =>
      'The MachiNow team uses these to check your shop. Your phone number stays private unless you choose to show it. We call once or match your Google Maps listing, then your shop goes live.';

  @override
  String get shopPhone => 'Shop phone number';

  @override
  String get enterPhone => 'Enter a phone number we can call';

  @override
  String get mapsLinkLabel => 'Google Maps link (optional)';

  @override
  String get mapsLinkHint => 'In Google Maps: Share → Copy link';

  @override
  String get mapsLinkInvalid => 'Paste a Google Maps link';

  @override
  String get sentForReview =>
      'Sent for review. You\'ll go live once we check it.';

  @override
  String get pendingBody =>
      'Customers can\'t see your shop yet. We check new shops within 1–2 days. You can get everything ready meanwhile.';

  @override
  String get notApproved => 'Not approved';

  @override
  String get rejectedBody =>
      'We couldn\'t confirm this shop. Check the phone number and Maps link in Edit setup and save to send it again.';

  @override
  String get adminSection => 'MachiNow team';

  @override
  String get adminReview => 'Review new shops';

  @override
  String get adminReviewBody =>
      'Preview only. At launch only your admin account sees this.';

  @override
  String get adminEmpty => 'No shops waiting. New sign-ups show up here.';

  @override
  String adminPendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shops waiting',
      one: '1 shop waiting',
    );
    return '$_temp0';
  }

  @override
  String get adminCall => 'Call';

  @override
  String get adminOpenMaps => 'Their Maps link';

  @override
  String get adminPinMap => 'Their pin';

  @override
  String get adminApprove => 'Approve';

  @override
  String get adminReject => 'Reject';

  @override
  String adminApproved(String name) {
    return '$name is live';
  }

  @override
  String adminRejected(String name) {
    return '$name was rejected';
  }

  @override
  String adminSubmitted(String ago) {
    return 'Signed up $ago';
  }

  @override
  String get adminNoMapsLink => 'No Maps link given';

  @override
  String get adminChecklist =>
      'Check: the phone is answered as this shop, the name and address match Google Maps, and the pin is at the shop.';

  @override
  String get sortNearestShort => 'Nearest';

  @override
  String get sortSeatsFreeShort => 'Free first';

  @override
  String get exploreNoSignIn => 'Explore without signing in';

  @override
  String get logInOrSignUp => 'Log in or sign up';

  @override
  String get customerAccountWhy =>
      'No account needed. An account keeps your saved spots on every phone, and you\'ll need one to reserve a seat later.';

  @override
  String get ownerSignUp => 'Sign up your restaurant';

  @override
  String get ownerLogIn => 'I already have an account: log in';

  @override
  String get ownerAccountWhy =>
      'Owners sign in so only you can change your shop\'s status.';

  @override
  String get back => 'Back';

  @override
  String get signUpTitle => 'Create your account';

  @override
  String get logInTitle => 'Welcome back';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get continueWithApple => 'Continue with Apple';

  @override
  String get continueWithLine => 'Continue with LINE';

  @override
  String get continueWithEmail => 'Continue with email';

  @override
  String get haveAccountLogIn => 'Already have an account? Log in';

  @override
  String get newHereSignUp => 'New here? Sign up';

  @override
  String get authPreviewNote =>
      'Preview: no real sign-in yet. It connects to Firebase at launch, and we never see your password.';

  @override
  String signedInPreview(String provider) {
    return 'Signed in with $provider (preview)';
  }

  @override
  String get settingsAccount => 'Account';

  @override
  String get notSignedIn => 'Not signed in';

  @override
  String get logOut => 'Log out';

  @override
  String get providerEmail => 'email';

  @override
  String adminSeats(int count) {
    return '$count seats';
  }

  @override
  String get appTagLive => 'TOKYO';

  @override
  String get settingsPrivacyPolicy => 'Privacy policy';

  @override
  String get settingsTerms => 'Terms of use';

  @override
  String signedInAs(String account) {
    return 'Signed in as $account';
  }

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password (8+ characters)';

  @override
  String get createAccountAction => 'Create account';

  @override
  String get logInAction => 'Log in';

  @override
  String get authLiveNote =>
      'Sign-in runs on Google Firebase. MachiNow never sees your Google password.';

  @override
  String get signInWrongPassword => 'Email or password is wrong.';

  @override
  String get signInEmailInUse =>
      'That email already has an account. Log in instead.';

  @override
  String get signInWeakPassword => 'Use at least 8 characters.';

  @override
  String get signInBadEmail => 'That email doesn\'t look right.';

  @override
  String get signInNetwork => 'No connection. Try again.';

  @override
  String get signInOther => 'Sign-in didn\'t work. Try again.';

  @override
  String helpEmailUs(String email) {
    return 'Email us: $email';
  }

  @override
  String get adminReviewBodyLive => 'Only your admin account sees this.';

  @override
  String get settingsWhatWeStoreBodyLive =>
      'No sign-in needed. Saved restaurants and settings stay on this device. Your location is only used to measure distance and is never sent. Shop owners\' details are stored on our server.';

  @override
  String get inboxShopReports => 'Shop reports';

  @override
  String get inboxMessages => 'Help messages';

  @override
  String inboxReply(String email) {
    return 'Reply to $email';
  }

  @override
  String get inboxUnknownShop => 'A shop that\'s no longer listed';

  @override
  String get insightsLiveNote =>
      'Counts from every customer, updated about once a minute.';

  @override
  String get noShopsYetTitle => 'No restaurants yet';

  @override
  String get noShopsYetBody =>
      'MachiNow is just starting. Shops appear here as they join. Run a restaurant? Switch to owner in Settings.';

  @override
  String get postNotApproved =>
      'You can post once MachiNow has approved your shop.';

  @override
  String get sendFailed =>
      'Couldn\'t send. Check your connection and try again.';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountSubtitle =>
      'Removes your sign-in, your restaurant, its photos, posts and insights';

  @override
  String get deleteAccountTitle => 'Delete your account?';

  @override
  String get deleteAccountBody =>
      'Your restaurant, its photos, posts and insights are removed for good, then your sign-in. This can\'t be undone. Messages you sent to the MachiNow team stay with the team.';

  @override
  String get deleteAccountGoogleNote =>
      'To be sure it\'s you, you\'ll be asked to sign in once more.';

  @override
  String get deleteAccountPassword => 'Your password';

  @override
  String get deleteAccountDone => 'Your account was deleted';

  @override
  String get signInDifferentAccount =>
      'That was a different account. Sign in with the account you want to delete.';

  @override
  String get resultsNearestYou => 'Nearest to you first';

  @override
  String get resultsNearestShibuya => 'Nearest to Shibuya first';

  @override
  String get resultsFreeFirst => 'Seats free first, then nearest';

  @override
  String clearFilters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Clear $count filters',
      one: 'Clear filter',
    );
    return '$_temp0';
  }

  @override
  String get filterUnder1000 => 'Under ¥1,000';

  @override
  String get filterLateNight => 'Late night';

  @override
  String get filterNoMatch => 'No restaurant matches this yet';

  @override
  String moreTags(int count) {
    return '+$count';
  }

  @override
  String get locating => 'Finding you…';

  @override
  String youAreNear(String area) {
    return 'You\'re near $area';
  }

  @override
  String get updateLocation => 'Update';

  @override
  String get locationFound => 'Distances are now measured from you.';

  @override
  String locationFoundNear(String area) {
    return 'Distances are now measured from you, near $area.';
  }

  @override
  String get locationDenied =>
      'Location wasn\'t allowed, so distances are still from Shibuya Station.';

  @override
  String get locationBlockedWeb =>
      'Your browser blocks location for MachiNow. Allow it in the site settings next to the address bar, then try again.';

  @override
  String get locationBlockedApp =>
      'Location is blocked for MachiNow. Allow it in your phone\'s settings, then try again.';

  @override
  String get locationNotFound =>
      'Couldn\'t find your location. Distances are still from Shibuya Station.';

  @override
  String get locationNotUpdated =>
      'Couldn\'t update your location. Using the last one.';

  @override
  String distanceFromYou(String distance) {
    return '$distance from you';
  }

  @override
  String distanceFromYouWalk(String distance, int minutes) {
    return '$distance · $minutes min walk from you';
  }

  @override
  String distanceFromShibuya(String distance) {
    return '$distance from Shibuya';
  }

  @override
  String distanceFromShibuyaWalk(String distance, int minutes) {
    return '$distance · $minutes min walk from Shibuya';
  }

  @override
  String get directionsNote => 'Opens Google Maps in a new tab.';

  @override
  String get directionsNoteApp => 'Opens your maps app.';

  @override
  String get directionsNoteShibuya =>
      'The route starts from where you are, not from Shibuya.';

  @override
  String get notifyOn => 'Alert on';

  @override
  String savedToast(String name) {
    return '$name saved';
  }

  @override
  String unsavedToast(String name) {
    return '$name removed from saved';
  }

  @override
  String stoppedNotifying(String name) {
    return 'Alert off for $name';
  }

  @override
  String get notifyButOff => 'Seats-free alerts are turned off in Settings.';

  @override
  String get turnOn => 'Turn on';

  @override
  String get notifyNote => 'Alerts only reach you while MachiNow is open.';

  @override
  String get savedAlertsOnly => 'Alerts on, not saved';

  @override
  String get infoTitle => 'Before you go';

  @override
  String get infoAddress => 'Address';

  @override
  String get infoHours => 'Hours';

  @override
  String get infoPhone => 'Phone';

  @override
  String get infoPrice => 'Price per person';

  @override
  String get infoMenu => 'Menu';

  @override
  String infoClosedOn(String days) {
    return 'Closed $days';
  }

  @override
  String get infoClosedToday => 'Closed today';

  @override
  String infoMissing(String items) {
    return 'Not added by the restaurant yet: $items.';
  }

  @override
  String get infoMenuNote => 'Prices are set by the restaurant and may change.';

  @override
  String get busyLegendBusy => 'Usually busy';

  @override
  String get busyLegendQuiet => 'Usually quieter';

  @override
  String get busyLegendNow => 'Now';

  @override
  String get busyLegendSource =>
      'Hours the restaurant told us are busy, not live numbers.';

  @override
  String get demoTag => 'Demo';

  @override
  String get demoNote =>
      'This is a made-up restaurant used to show how MachiNow works.';

  @override
  String get adminMarkDemo => 'Mark as demo';

  @override
  String get adminUnmarkDemo => 'Remove demo label';

  @override
  String get feedRefresh => 'Refresh';

  @override
  String get feedUpToDate => 'The Feed is up to date.';

  @override
  String get feedRefreshFailed =>
      'Couldn\'t refresh. Check your connection and try again.';

  @override
  String get ownerIntroFree => 'Free for restaurants. No card needed.';

  @override
  String get ownerIntroHow => 'How to get your shop on MachiNow';

  @override
  String get ownerIntroStep1 =>
      'Create an account, so only you can change your shop';

  @override
  String get ownerIntroStep2 =>
      'Add your shop, with photos of your business permit and shop front';

  @override
  String get ownerIntroStep3 =>
      'We check it\'s really yours, usually within 1–2 days';

  @override
  String get ownerIntroStep4 => 'Go live and update your seats with one tap';

  @override
  String get setupCustomerInfo => 'For your shop\'s page (optional)';

  @override
  String get setupCustomerInfoBody =>
      'Customers see this before they decide to come.';

  @override
  String get setupAddress => 'Street address';

  @override
  String get setupAddressHint => 'e.g. 1-2-3 Oyamacho, Itabashi-ku';

  @override
  String get setupNoLinks => 'Words only, no links please.';

  @override
  String get setupOpens => 'Opens';

  @override
  String get setupCloses => 'Closes';

  @override
  String get setupBreak => 'We close between lunch and dinner';

  @override
  String get setupBreakStarts => 'Break starts';

  @override
  String get setupBreakEnds => 'Break ends';

  @override
  String get setupHoursInvalid =>
      'Check the hours: each time must be later than the one before.';

  @override
  String get setupClosedOn => 'Closed on';

  @override
  String get setupMenu => 'Short menu, one dish per line';

  @override
  String get setupMenuHint => 'Chicken momo ¥800\nThali set ¥1,200';

  @override
  String setupMenuTooLong(int lines) {
    return 'Up to $lines dishes, please.';
  }

  @override
  String get setupShowPhone => 'Show our phone number to customers';

  @override
  String get setupNotSaved =>
      'Couldn\'t save. Check your connection and try again.';

  @override
  String get notSetTime => 'Not set';

  @override
  String closedOpensToday(String time) {
    return 'Closed right now. Opens at $time.';
  }

  @override
  String closedOpensTomorrow(String time) {
    return 'Closed right now. Opens tomorrow at $time.';
  }

  @override
  String closedOpensOn(String day, String time) {
    return 'Closed right now. Opens $day at $time.';
  }

  @override
  String get saveWaiting =>
      'No answer from the server yet. Keep the app open: this is sent as soon as you\'re connected.';

  @override
  String get statusNotSaved =>
      'Not saved. Customers still see your last status. Try again.';

  @override
  String get outsideHoursWarning =>
      'It is outside the opening hours you posted, so customers see \"Closed\". If you are open now, change the hours in Edit setup.';

  @override
  String get shopChangedMeanwhile =>
      'The shop just changed its details. Check them again before you approve.';
}
