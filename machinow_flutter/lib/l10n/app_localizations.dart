import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ja'),
  ];

  /// No description provided for @appTagPreview.
  ///
  /// In en, this message translates to:
  /// **'TOKYO · PREVIEW'**
  String get appTagPreview;

  /// No description provided for @seatAlert.
  ///
  /// In en, this message translates to:
  /// **'{name} has seats free now'**
  String seatAlert(String name);

  /// No description provided for @seatAlertView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get seatAlertView;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search curry, momo, biryani, a name…'**
  String get searchHint;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterSeatsFree.
  ///
  /// In en, this message translates to:
  /// **'Seats free'**
  String get filterSeatsFree;

  /// No description provided for @resultsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 restaurant} other{{count} restaurants}}'**
  String resultsCount(int count);

  /// No description provided for @sortTooltip.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sortTooltip;

  /// No description provided for @sortNearest.
  ///
  /// In en, this message translates to:
  /// **'Nearest first'**
  String get sortNearest;

  /// No description provided for @sortSeatsFree.
  ///
  /// In en, this message translates to:
  /// **'Seats free first'**
  String get sortSeatsFree;

  /// No description provided for @useMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my location'**
  String get useMyLocation;

  /// No description provided for @noResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'No restaurants match'**
  String get noResultsTitle;

  /// No description provided for @noResultsBody.
  ///
  /// In en, this message translates to:
  /// **'Try another dish, or show everything again.'**
  String get noResultsBody;

  /// No description provided for @restoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore sample restaurants?'**
  String get restoreTitle;

  /// No description provided for @restoreBody.
  ///
  /// In en, this message translates to:
  /// **'The made-up sample restaurants go back to how they started. Your own restaurant, if you set one up on this phone, is kept.'**
  String get restoreBody;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @previewNote.
  ///
  /// In en, this message translates to:
  /// **'Preview version: restaurants and numbers are samples.'**
  String get previewNote;

  /// No description provided for @restoreSamples.
  ///
  /// In en, this message translates to:
  /// **'Restore sample restaurants'**
  String get restoreSamples;

  /// No description provided for @updatedAgo.
  ///
  /// In en, this message translates to:
  /// **'Updated {ago}'**
  String updatedAgo(String ago);

  /// No description provided for @notJoinedShort.
  ///
  /// In en, this message translates to:
  /// **'Hasn\'t joined yet'**
  String get notJoinedShort;

  /// No description provided for @noLongerListed.
  ///
  /// In en, this message translates to:
  /// **'This restaurant is no longer listed.'**
  String get noLongerListed;

  /// No description provided for @directions.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get directions;

  /// No description provided for @notifyMe.
  ///
  /// In en, this message translates to:
  /// **'Notify me'**
  String get notifyMe;

  /// No description provided for @willNotify.
  ///
  /// In en, this message translates to:
  /// **'While MachiNow is open, we\'ll tell you when {name} has seats free.'**
  String willNotify(String name);

  /// No description provided for @notJoinedLong.
  ///
  /// In en, this message translates to:
  /// **'This restaurant hasn\'t joined MachiNow yet, so there are no live updates.'**
  String get notJoinedLong;

  /// No description provided for @closedNow.
  ///
  /// In en, this message translates to:
  /// **'Closed right now.'**
  String get closedNow;

  /// No description provided for @outdatedLong.
  ///
  /// In en, this message translates to:
  /// **'Staff have not posted an update for a while, so we are not showing an old status.'**
  String get outdatedLong;

  /// No description provided for @rightNow.
  ///
  /// In en, this message translates to:
  /// **'Right now'**
  String get rightNow;

  /// No description provided for @metricSeatsOpen.
  ///
  /// In en, this message translates to:
  /// **'Seats open'**
  String get metricSeatsOpen;

  /// No description provided for @metricWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get metricWaiting;

  /// No description provided for @metricWait.
  ///
  /// In en, this message translates to:
  /// **'Wait'**
  String get metricWait;

  /// No description provided for @metricNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get metricNone;

  /// No description provided for @metricAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask'**
  String get metricAsk;

  /// No description provided for @usuallyBusy.
  ///
  /// In en, this message translates to:
  /// **'Usually busy'**
  String get usuallyBusy;

  /// No description provided for @trustJoined.
  ///
  /// In en, this message translates to:
  /// **'Only this restaurant\'s own staff can post its status. Last update {ago}.'**
  String trustJoined(String ago);

  /// No description provided for @trustNotJoined.
  ///
  /// In en, this message translates to:
  /// **'Only a restaurant\'s own staff can post updates, so nobody can post fake ones.'**
  String get trustNotJoined;

  /// No description provided for @countSeatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Count seats exactly'**
  String get countSeatsTitle;

  /// No description provided for @countSeatsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Optional. Use − / + instead of the three buttons.'**
  String get countSeatsSubtitle;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo last tap'**
  String get undo;

  /// No description provided for @editSetup.
  ///
  /// In en, this message translates to:
  /// **'Edit setup'**
  String get editSetup;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Show customers you have seats'**
  String get welcomeTitle;

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Set up once, then a single tap tells nearby customers if you have seats free, are getting busy or are full.'**
  String get welcomeBody;

  /// No description provided for @welcomePoint1.
  ///
  /// In en, this message translates to:
  /// **'One tap to update, from any phone at the counter'**
  String get welcomePoint1;

  /// No description provided for @welcomePoint2.
  ///
  /// In en, this message translates to:
  /// **'Only your staff can change your status'**
  String get welcomePoint2;

  /// No description provided for @welcomePoint3.
  ///
  /// In en, this message translates to:
  /// **'Post a wait time so people know before they walk over'**
  String get welcomePoint3;

  /// No description provided for @setUpRestaurant.
  ///
  /// In en, this message translates to:
  /// **'Set up your restaurant'**
  String get setUpRestaurant;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @closed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get closed;

  /// No description provided for @customersSee.
  ///
  /// In en, this message translates to:
  /// **'Customers see '**
  String get customersSee;

  /// No description provided for @lastUpdate.
  ///
  /// In en, this message translates to:
  /// **'Last update {ago}'**
  String lastUpdate(String ago);

  /// No description provided for @notVerifiedNote.
  ///
  /// In en, this message translates to:
  /// **'Customers will see your shop once MachiNow checks it is real, by phone or your Google Maps listing. This usually takes less than a day.'**
  String get notVerifiedNote;

  /// No description provided for @outdatedWarning.
  ///
  /// In en, this message translates to:
  /// **'No update for over 3 hours, so customers see \"Not updated lately\". Tap a button below to go live again.'**
  String get outdatedWarning;

  /// No description provided for @levelSeatsFree.
  ///
  /// In en, this message translates to:
  /// **'Seats free'**
  String get levelSeatsFree;

  /// No description provided for @levelGettingBusy.
  ///
  /// In en, this message translates to:
  /// **'Getting busy'**
  String get levelGettingBusy;

  /// No description provided for @levelFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get levelFull;

  /// No description provided for @howIsItNow.
  ///
  /// In en, this message translates to:
  /// **'How is it right now?'**
  String get howIsItNow;

  /// No description provided for @exactCounts.
  ///
  /// In en, this message translates to:
  /// **'Exact counts'**
  String get exactCounts;

  /// No description provided for @seatsTaken.
  ///
  /// In en, this message translates to:
  /// **'Seats taken'**
  String get seatsTaken;

  /// No description provided for @allSeatsTaken.
  ///
  /// In en, this message translates to:
  /// **'All seats taken'**
  String get allSeatsTaken;

  /// No description provided for @seatsOpenCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 seat open} other{{count} seats open}}'**
  String seatsOpenCount(int count);

  /// No description provided for @peopleWaiting.
  ///
  /// In en, this message translates to:
  /// **'People waiting'**
  String get peopleWaiting;

  /// No description provided for @countPeopleNotGroups.
  ///
  /// In en, this message translates to:
  /// **'Count people, not groups'**
  String get countPeopleNotGroups;

  /// No description provided for @minusOne.
  ///
  /// In en, this message translates to:
  /// **'{label} minus one'**
  String minusOne(String label);

  /// No description provided for @plusOne.
  ///
  /// In en, this message translates to:
  /// **'{label} plus one'**
  String plusOne(String label);

  /// No description provided for @waitTimeOptional.
  ///
  /// In en, this message translates to:
  /// **'Wait time (optional)'**
  String get waitTimeOptional;

  /// No description provided for @notSure.
  ///
  /// In en, this message translates to:
  /// **'Not sure'**
  String get notSure;

  /// No description provided for @liveNow.
  ///
  /// In en, this message translates to:
  /// **'You\'re live on MachiNow'**
  String get liveNow;

  /// No description provided for @setupSaved.
  ///
  /// In en, this message translates to:
  /// **'Setup saved'**
  String get setupSaved;

  /// No description provided for @editSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit setup'**
  String get editSetupTitle;

  /// No description provided for @restaurantName.
  ///
  /// In en, this message translates to:
  /// **'Restaurant name'**
  String get restaurantName;

  /// No description provided for @enterName.
  ///
  /// In en, this message translates to:
  /// **'Enter your restaurant\'s name'**
  String get enterName;

  /// No description provided for @area.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get area;

  /// No description provided for @areaHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Shibuya'**
  String get areaHint;

  /// No description provided for @enterArea.
  ///
  /// In en, this message translates to:
  /// **'Enter the area'**
  String get enterArea;

  /// No description provided for @numberOfSeats.
  ///
  /// In en, this message translates to:
  /// **'Number of seats'**
  String get numberOfSeats;

  /// No description provided for @seatsRange.
  ///
  /// In en, this message translates to:
  /// **'Enter a number from 1 to {max}'**
  String seatsRange(int max);

  /// No description provided for @pricePerPerson.
  ///
  /// In en, this message translates to:
  /// **'Price per person'**
  String get pricePerPerson;

  /// No description provided for @priceUnder1000.
  ///
  /// In en, this message translates to:
  /// **'Under ¥1,000'**
  String get priceUnder1000;

  /// No description provided for @price1000to2000.
  ///
  /// In en, this message translates to:
  /// **'¥1,000–2,000'**
  String get price1000to2000;

  /// No description provided for @priceOver2000.
  ///
  /// In en, this message translates to:
  /// **'Over ¥2,000'**
  String get priceOver2000;

  /// No description provided for @whatYouServe.
  ///
  /// In en, this message translates to:
  /// **'What you serve'**
  String get whatYouServe;

  /// No description provided for @pickAtLeastOne.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one'**
  String get pickAtLeastOne;

  /// No description provided for @usuallyBusyAt.
  ///
  /// In en, this message translates to:
  /// **'Usually busy at'**
  String get usuallyBusyAt;

  /// No description provided for @saveAndGoLive.
  ///
  /// In en, this message translates to:
  /// **'Save and go live'**
  String get saveAndGoLive;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @notPinned.
  ///
  /// In en, this message translates to:
  /// **'Not pinned yet. Stand inside your restaurant and tap the button.'**
  String get notPinned;

  /// No description provided for @pinnedSample.
  ///
  /// In en, this message translates to:
  /// **'Pinned at Shibuya Station (test spot). Customers will see the wrong distance.'**
  String get pinnedSample;

  /// No description provided for @pinnedAt.
  ///
  /// In en, this message translates to:
  /// **'Pinned at {coords}'**
  String pinnedAt(String coords);

  /// No description provided for @pinMissing.
  ///
  /// In en, this message translates to:
  /// **'Pin your restaurant so customers can find it'**
  String get pinMissing;

  /// No description provided for @pinHere.
  ///
  /// In en, this message translates to:
  /// **'Pin at my current location'**
  String get pinHere;

  /// No description provided for @pinAgain.
  ///
  /// In en, this message translates to:
  /// **'Pin again here'**
  String get pinAgain;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings to allow location'**
  String get openSettings;

  /// No description provided for @useSampleSpot.
  ///
  /// In en, this message translates to:
  /// **'Testing? Use Shibuya Station instead'**
  String get useSampleSpot;

  /// No description provided for @locServiceOff.
  ///
  /// In en, this message translates to:
  /// **'Location is turned off on this phone. Turn it on and try again.'**
  String get locServiceOff;

  /// No description provided for @locDenied.
  ///
  /// In en, this message translates to:
  /// **'MachiNow needs location permission to pin your restaurant.'**
  String get locDenied;

  /// No description provided for @locDeniedForever.
  ///
  /// In en, this message translates to:
  /// **'Location permission is blocked for MachiNow.'**
  String get locDeniedForever;

  /// No description provided for @locUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t get a location. Try again near a window.'**
  String get locUnavailable;

  /// No description provided for @statusSeatsFree.
  ///
  /// In en, this message translates to:
  /// **'Seats free'**
  String get statusSeatsFree;

  /// No description provided for @statusNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get statusNormal;

  /// No description provided for @statusBusy.
  ///
  /// In en, this message translates to:
  /// **'Busy'**
  String get statusBusy;

  /// No description provided for @statusFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get statusFull;

  /// No description provided for @statusClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get statusClosed;

  /// No description provided for @statusOutdated.
  ///
  /// In en, this message translates to:
  /// **'Not updated lately'**
  String get statusOutdated;

  /// No description provided for @statusNoLiveData.
  ///
  /// In en, this message translates to:
  /// **'No live data'**
  String get statusNoLiveData;

  /// No description provided for @statusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status: {status}'**
  String statusLabel(String status);

  /// No description provided for @badgeSeatsTakenOf.
  ///
  /// In en, this message translates to:
  /// **'{taken}/{seats} seats taken'**
  String badgeSeatsTakenOf(int seats, int taken);

  /// No description provided for @badgeSeatsAvailable.
  ///
  /// In en, this message translates to:
  /// **'Seats available'**
  String get badgeSeatsAvailable;

  /// No description provided for @badgeGettingBusy.
  ///
  /// In en, this message translates to:
  /// **'Getting busy'**
  String get badgeGettingBusy;

  /// No description provided for @badgeAllTaken.
  ///
  /// In en, this message translates to:
  /// **'All seats taken'**
  String get badgeAllTaken;

  /// No description provided for @sentenceSeatsFree.
  ///
  /// In en, this message translates to:
  /// **'Seats available now'**
  String get sentenceSeatsFree;

  /// No description provided for @sentenceGettingBusy.
  ///
  /// In en, this message translates to:
  /// **'Getting busy, you may wait a little'**
  String get sentenceGettingBusy;

  /// No description provided for @sentenceFull.
  ///
  /// In en, this message translates to:
  /// **'All seats taken right now'**
  String get sentenceFull;

  /// No description provided for @sentenceAllSeatsTaken.
  ///
  /// In en, this message translates to:
  /// **'All {seats} seats taken'**
  String sentenceAllSeatsTaken(int seats);

  /// No description provided for @sentenceSeatsOpenOf.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 seat open of {seats}} other{{count} seats open of {seats}}}'**
  String sentenceSeatsOpenOf(int count, int seats);

  /// No description provided for @askAtDoor.
  ///
  /// In en, this message translates to:
  /// **'Ask at the door'**
  String get askAtDoor;

  /// No description provided for @waitSuffix.
  ///
  /// In en, this message translates to:
  /// **'{wait} wait'**
  String waitSuffix(String wait);

  /// No description provided for @noWait.
  ///
  /// In en, this message translates to:
  /// **'No wait'**
  String get noWait;

  /// No description provided for @waitMinutes.
  ///
  /// In en, this message translates to:
  /// **'~{minutes} min'**
  String waitMinutes(int minutes);

  /// No description provided for @waitHours.
  ///
  /// In en, this message translates to:
  /// **'~{hours} h'**
  String waitHours(int hours);

  /// No description provided for @waitHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'~{hours} h {minutes} min'**
  String waitHoursMinutes(int hours, int minutes);

  /// No description provided for @agoNever.
  ///
  /// In en, this message translates to:
  /// **'never'**
  String get agoNever;

  /// No description provided for @agoJustNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get agoJustNow;

  /// No description provided for @agoMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m ago'**
  String agoMinutes(int minutes);

  /// No description provided for @agoHours.
  ///
  /// In en, this message translates to:
  /// **'{hours}h ago'**
  String agoHours(int hours);

  /// No description provided for @agoDays.
  ///
  /// In en, this message translates to:
  /// **'{days}d ago'**
  String agoDays(int days);

  /// No description provided for @hintQuieterFrom.
  ///
  /// In en, this message translates to:
  /// **'Usually quieter from {hour}:00'**
  String hintQuieterFrom(int hour);

  /// No description provided for @hintGoNow.
  ///
  /// In en, this message translates to:
  /// **'Gets busy at {hour}:00, go now'**
  String hintGoNow(int hour);

  /// No description provided for @navExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get navExplore;

  /// No description provided for @navFeed.
  ///
  /// In en, this message translates to:
  /// **'Feed'**
  String get navFeed;

  /// No description provided for @feedTitle.
  ///
  /// In en, this message translates to:
  /// **'Feed'**
  String get feedTitle;

  /// No description provided for @feedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s specials and live seats near you'**
  String get feedSubtitle;

  /// No description provided for @feedSeatsFreeNow.
  ///
  /// In en, this message translates to:
  /// **'Seats free now'**
  String get feedSeatsFreeNow;

  /// No description provided for @feedFromSaved.
  ///
  /// In en, this message translates to:
  /// **'From your saved spots'**
  String get feedFromSaved;

  /// No description provided for @feedNearby.
  ///
  /// In en, this message translates to:
  /// **'Near you'**
  String get feedNearby;

  /// No description provided for @feedEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing posted yet'**
  String get feedEmptyTitle;

  /// No description provided for @feedEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'The Feed is where restaurants post today\'s specials and deals. A place also shows up here for an hour when it gets seats free. Posts disappear after 24 hours.'**
  String get feedEmptyBody;

  /// No description provided for @feedSeatsFreeCaption.
  ///
  /// In en, this message translates to:
  /// **'Seats free right now. Walk over!'**
  String get feedSeatsFreeCaption;

  /// No description provided for @feedLike.
  ///
  /// In en, this message translates to:
  /// **'Like'**
  String get feedLike;

  /// No description provided for @postKindSpecial.
  ///
  /// In en, this message translates to:
  /// **'Today\'s special'**
  String get postKindSpecial;

  /// No description provided for @postKindOffer.
  ///
  /// In en, this message translates to:
  /// **'Deal'**
  String get postKindOffer;

  /// No description provided for @postKindNewDish.
  ///
  /// In en, this message translates to:
  /// **'New dish'**
  String get postKindNewDish;

  /// No description provided for @postKindNews.
  ///
  /// In en, this message translates to:
  /// **'News'**
  String get postKindNews;

  /// No description provided for @postPanelTitle.
  ///
  /// In en, this message translates to:
  /// **'Post to the Feed'**
  String get postPanelTitle;

  /// No description provided for @postPanelBody.
  ///
  /// In en, this message translates to:
  /// **'Share today\'s special or a deal. Nearby customers see it for 24 hours.'**
  String get postPanelBody;

  /// No description provided for @postPanelPending.
  ///
  /// In en, this message translates to:
  /// **'Customers see your posts once your shop is approved.'**
  String get postPanelPending;

  /// No description provided for @postNew.
  ///
  /// In en, this message translates to:
  /// **'New post'**
  String get postNew;

  /// No description provided for @postLimit.
  ///
  /// In en, this message translates to:
  /// **'Up to {count} posts at a time. Delete one to post again.'**
  String postLimit(int count);

  /// No description provided for @postHint.
  ///
  /// In en, this message translates to:
  /// **'Butter chicken set ¥1,000, today only!'**
  String get postHint;

  /// No description provided for @postAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get postAddPhoto;

  /// No description provided for @postRemovePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get postRemovePhoto;

  /// No description provided for @postSend.
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get postSend;

  /// No description provided for @postDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete post'**
  String get postDelete;

  /// No description provided for @postEmpty.
  ///
  /// In en, this message translates to:
  /// **'Write something first.'**
  String get postEmpty;

  /// No description provided for @postTooLong.
  ///
  /// In en, this message translates to:
  /// **'Keep it to 140 characters.'**
  String get postTooLong;

  /// No description provided for @postHasLink.
  ///
  /// In en, this message translates to:
  /// **'Links aren\'t allowed in posts.'**
  String get postHasLink;

  /// No description provided for @postNoShop.
  ///
  /// In en, this message translates to:
  /// **'Set up your restaurant first.'**
  String get postNoShop;

  /// No description provided for @postSent.
  ///
  /// In en, this message translates to:
  /// **'Posted! Nearby customers can see it for 24 hours.'**
  String get postSent;

  /// No description provided for @postHoursLeft.
  ///
  /// In en, this message translates to:
  /// **'{hours}h left'**
  String postHoursLeft(int hours);

  /// No description provided for @feedStories.
  ///
  /// In en, this message translates to:
  /// **'Today\'s posts'**
  String get feedStories;

  /// No description provided for @storySeeShop.
  ///
  /// In en, this message translates to:
  /// **'See restaurant'**
  String get storySeeShop;

  /// No description provided for @storyOpen.
  ///
  /// In en, this message translates to:
  /// **'See today\'s posts'**
  String get storyOpen;

  /// No description provided for @detailToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get detailToday;

  /// No description provided for @addPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addPhoto;

  /// No description provided for @changePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get changePhoto;

  /// No description provided for @adminNoPermit.
  ///
  /// In en, this message translates to:
  /// **'No permit number given'**
  String get adminNoPermit;

  /// No description provided for @checkPhotosPrivate.
  ///
  /// In en, this message translates to:
  /// **'Only the MachiNow team sees these photos. Both are needed before we can review your shop.'**
  String get checkPhotosPrivate;

  /// No description provided for @flagNone.
  ///
  /// In en, this message translates to:
  /// **'No red flags'**
  String get flagNone;

  /// No description provided for @flagNoMapsLink.
  ///
  /// In en, this message translates to:
  /// **'No Google Maps link'**
  String get flagNoMapsLink;

  /// No description provided for @flagPinFar.
  ///
  /// In en, this message translates to:
  /// **'Pin is far from the Maps place'**
  String get flagPinFar;

  /// No description provided for @flagShortLink.
  ///
  /// In en, this message translates to:
  /// **'Short Maps link: open it to check the place'**
  String get flagShortLink;

  /// No description provided for @flagPhoneReused.
  ///
  /// In en, this message translates to:
  /// **'Phone used by another shop'**
  String get flagPhoneReused;

  /// No description provided for @flagMobilePhone.
  ///
  /// In en, this message translates to:
  /// **'Mobile number: call to check'**
  String get flagMobilePhone;

  /// No description provided for @flagNoPermit.
  ///
  /// In en, this message translates to:
  /// **'No business permit'**
  String get flagNoPermit;

  /// No description provided for @flagNoStorefront.
  ///
  /// In en, this message translates to:
  /// **'No storefront photo'**
  String get flagNoStorefront;

  /// No description provided for @flagSameName.
  ///
  /// In en, this message translates to:
  /// **'Same name as a shop nearby'**
  String get flagSameName;

  /// No description provided for @insightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your shop'**
  String get insightsTitle;

  /// No description provided for @insightsToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get insightsToday;

  /// No description provided for @insightsWeek.
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get insightsWeek;

  /// No description provided for @insightViews.
  ///
  /// In en, this message translates to:
  /// **'Views'**
  String get insightViews;

  /// No description provided for @insightDirections.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get insightDirections;

  /// No description provided for @insightShares.
  ///
  /// In en, this message translates to:
  /// **'Shares'**
  String get insightShares;

  /// No description provided for @insightSaves.
  ///
  /// In en, this message translates to:
  /// **'Saves'**
  String get insightSaves;

  /// No description provided for @insightsPreviewNote.
  ///
  /// In en, this message translates to:
  /// **'Preview: counts taps on this phone. At launch you\'ll see everyone\'s.'**
  String get insightsPreviewNote;

  /// No description provided for @permitNumber.
  ///
  /// In en, this message translates to:
  /// **'Business permit number (optional)'**
  String get permitNumber;

  /// No description provided for @permitHint.
  ///
  /// In en, this message translates to:
  /// **'From your 飲食店営業許可証. Only the MachiNow team sees it.'**
  String get permitHint;

  /// No description provided for @permitInvalid.
  ///
  /// In en, this message translates to:
  /// **'Just the number, please.'**
  String get permitInvalid;

  /// No description provided for @permitPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo of your business permit'**
  String get permitPhoto;

  /// No description provided for @storefrontPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo of your shop front'**
  String get storefrontPhoto;

  /// No description provided for @settingsHeaderStyle.
  ///
  /// In en, this message translates to:
  /// **'Header style'**
  String get settingsHeaderStyle;

  /// No description provided for @styleSunset.
  ///
  /// In en, this message translates to:
  /// **'Sunset'**
  String get styleSunset;

  /// No description provided for @styleSakura.
  ///
  /// In en, this message translates to:
  /// **'Sakura'**
  String get styleSakura;

  /// No description provided for @styleMatcha.
  ///
  /// In en, this message translates to:
  /// **'Matcha'**
  String get styleMatcha;

  /// No description provided for @styleIndigo.
  ///
  /// In en, this message translates to:
  /// **'Indigo'**
  String get styleIndigo;

  /// No description provided for @styleMarigold.
  ///
  /// In en, this message translates to:
  /// **'Marigold'**
  String get styleMarigold;

  /// No description provided for @shortLinkNote.
  ///
  /// In en, this message translates to:
  /// **'Short links are checked by our team. For an exact pin, open your place in Google Maps on a computer and paste the long link.'**
  String get shortLinkNote;

  /// No description provided for @useLinkPin.
  ///
  /// In en, this message translates to:
  /// **'Use the pin from this link'**
  String get useLinkPin;

  /// No description provided for @pinFarFromLink.
  ///
  /// In en, this message translates to:
  /// **'Your pin is {meters} m from your Google Maps place. Use the pin from the link, or pin again at the shop.'**
  String pinFarFromLink(int meters);

  /// No description provided for @specialDishLabel.
  ///
  /// In en, this message translates to:
  /// **'Your special dish (optional)'**
  String get specialDishLabel;

  /// No description provided for @specialDishHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Jhol momo'**
  String get specialDishHint;

  /// No description provided for @specialDishInvalid.
  ///
  /// In en, this message translates to:
  /// **'Just the dish name, please.'**
  String get specialDishInvalid;

  /// No description provided for @knownFor.
  ///
  /// In en, this message translates to:
  /// **'Known for {dish}'**
  String knownFor(String dish);

  /// No description provided for @settingsHelp.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get settingsHelp;

  /// No description provided for @helpTitle.
  ///
  /// In en, this message translates to:
  /// **'Help & FAQ'**
  String get helpTitle;

  /// No description provided for @helpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Answers to common questions'**
  String get helpSubtitle;

  /// No description provided for @helpFaq.
  ///
  /// In en, this message translates to:
  /// **'Common questions'**
  String get helpFaq;

  /// No description provided for @helpStillStuck.
  ///
  /// In en, this message translates to:
  /// **'Still stuck?'**
  String get helpStillStuck;

  /// No description provided for @helpContactBody.
  ///
  /// In en, this message translates to:
  /// **'Tell us what happened. We read every message and reply within a day if you leave a way to reach you.'**
  String get helpContactBody;

  /// No description provided for @helpReport.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get helpReport;

  /// No description provided for @helpWhatHappened.
  ///
  /// In en, this message translates to:
  /// **'What happened?'**
  String get helpWhatHappened;

  /// No description provided for @helpWhatHappenedHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. I tapped Full but customers still see Seats free'**
  String get helpWhatHappenedHint;

  /// No description provided for @helpEmpty.
  ///
  /// In en, this message translates to:
  /// **'Please write what happened.'**
  String get helpEmpty;

  /// No description provided for @helpContactLabel.
  ///
  /// In en, this message translates to:
  /// **'Email or LINE ID (optional)'**
  String get helpContactLabel;

  /// No description provided for @helpContactHelper.
  ///
  /// In en, this message translates to:
  /// **'Only if you\'d like a reply. Only the MachiNow team sees it.'**
  String get helpContactHelper;

  /// No description provided for @helpAttached.
  ///
  /// In en, this message translates to:
  /// **'We\'ll attach the app version, your device type and that you use MachiNow as: {role}. Nothing else.'**
  String helpAttached(String role);

  /// No description provided for @helpSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get helpSend;

  /// No description provided for @helpSent.
  ///
  /// In en, this message translates to:
  /// **'Sent. Thank you!'**
  String get helpSent;

  /// No description provided for @helpTooLong.
  ///
  /// In en, this message translates to:
  /// **'That\'s too long to send. Please shorten it.'**
  String get helpTooLong;

  /// No description provided for @topicBug.
  ///
  /// In en, this message translates to:
  /// **'Something\'s broken'**
  String get topicBug;

  /// No description provided for @topicAccount.
  ///
  /// In en, this message translates to:
  /// **'Sign-in / account'**
  String get topicAccount;

  /// No description provided for @topicMyShop.
  ///
  /// In en, this message translates to:
  /// **'My shop'**
  String get topicMyShop;

  /// No description provided for @topicIdea.
  ///
  /// In en, this message translates to:
  /// **'Idea'**
  String get topicIdea;

  /// No description provided for @topicOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get topicOther;

  /// No description provided for @inboxTitle.
  ///
  /// In en, this message translates to:
  /// **'Messages from users'**
  String get inboxTitle;

  /// No description provided for @inboxEmpty.
  ///
  /// In en, this message translates to:
  /// **'No messages yet.'**
  String get inboxEmpty;

  /// No description provided for @tipShortcuts.
  ///
  /// In en, this message translates to:
  /// **'Busy? Press and hold the MachiNow app icon to set Seats free, Getting busy or Full without opening this screen.'**
  String get tipShortcuts;

  /// No description provided for @tipDismiss.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get tipDismiss;

  /// No description provided for @faqCustomerQ1.
  ///
  /// In en, this message translates to:
  /// **'Is \"Seats free\" real-time?'**
  String get faqCustomerQ1;

  /// No description provided for @faqCustomerA1.
  ///
  /// In en, this message translates to:
  /// **'Yes. Only the restaurant\'s own staff can change it, and each card shows when they last did. After 3 hours without an update it shows as outdated.'**
  String get faqCustomerA1;

  /// No description provided for @faqCustomerQ2.
  ///
  /// In en, this message translates to:
  /// **'How do I get told when a place frees up?'**
  String get faqCustomerQ2;

  /// No description provided for @faqCustomerA2.
  ///
  /// In en, this message translates to:
  /// **'Open the restaurant and tap Notify me. While MachiNow is open, we show a message when it turns to Seats free. Alerts don\'t reach you when the app is closed yet. The heart only saves a place to your list.'**
  String get faqCustomerA2;

  /// No description provided for @faqCustomerQ3.
  ///
  /// In en, this message translates to:
  /// **'Do I need an account?'**
  String get faqCustomerQ3;

  /// No description provided for @faqCustomerA3.
  ///
  /// In en, this message translates to:
  /// **'No. Browsing, saving, alerts and sharing all work without one. You\'ll only need one to reserve a seat, once that arrives.'**
  String get faqCustomerA3;

  /// No description provided for @faqCustomerQ4.
  ///
  /// In en, this message translates to:
  /// **'A shop looks fake or the info is wrong'**
  String get faqCustomerQ4;

  /// No description provided for @faqCustomerA4.
  ///
  /// In en, this message translates to:
  /// **'Open the shop, tap ⋯ at the top and choose Report this shop. Our team checks every report.'**
  String get faqCustomerA4;

  /// No description provided for @faqCustomerQ5.
  ///
  /// In en, this message translates to:
  /// **'Why can\'t I find a shop?'**
  String get faqCustomerQ5;

  /// No description provided for @faqCustomerA5.
  ///
  /// In en, this message translates to:
  /// **'Search by name, area, dish (e.g. momo) or cuisine. New shops appear after our team approves them. If it\'s still missing, invite it from the app!'**
  String get faqCustomerA5;

  /// No description provided for @faqOwnerQ1.
  ///
  /// In en, this message translates to:
  /// **'What\'s the fastest way to update?'**
  String get faqOwnerQ1;

  /// No description provided for @faqOwnerA1.
  ///
  /// In en, this message translates to:
  /// **'One tap on Seats free, Getting busy or Full. Even faster: press and hold the MachiNow app icon and pick one, without opening the app.'**
  String get faqOwnerA1;

  /// No description provided for @faqOwnerQ2.
  ///
  /// In en, this message translates to:
  /// **'Why can\'t customers see my shop yet?'**
  String get faqOwnerQ2;

  /// No description provided for @faqOwnerA2.
  ///
  /// In en, this message translates to:
  /// **'New shops are checked by our team first, usually within a day. We may call the number on your Google Maps listing. Adding your permit and a storefront photo makes it faster.'**
  String get faqOwnerA2;

  /// No description provided for @faqOwnerQ3.
  ///
  /// In en, this message translates to:
  /// **'How do I post today\'s special?'**
  String get faqOwnerQ3;

  /// No description provided for @faqOwnerA3.
  ///
  /// In en, this message translates to:
  /// **'On your shop screen, under Post to the Feed, tap New post. Posts show to nearby customers for 24 hours. Up to 3 at a time.'**
  String get faqOwnerA3;

  /// No description provided for @faqOwnerQ4.
  ///
  /// In en, this message translates to:
  /// **'Who can change my shop\'s status?'**
  String get faqOwnerQ4;

  /// No description provided for @faqOwnerA4.
  ///
  /// In en, this message translates to:
  /// **'Only people signed in to your shop\'s account. Customers can never change it.'**
  String get faqOwnerA4;

  /// No description provided for @faqOwnerQ5.
  ///
  /// In en, this message translates to:
  /// **'What do the numbers in Your shop mean?'**
  String get faqOwnerQ5;

  /// No description provided for @faqOwnerA5.
  ///
  /// In en, this message translates to:
  /// **'Views: people who opened your page. Directions: people who asked for the way. Shares and saves: people who sent your shop to a friend or saved it.'**
  String get faqOwnerA5;

  /// No description provided for @navSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get navSaved;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @heroHiAnon.
  ///
  /// In en, this message translates to:
  /// **'Hey there 👋'**
  String get heroHiAnon;

  /// No description provided for @heroTitle.
  ///
  /// In en, this message translates to:
  /// **'Where are we eating?'**
  String get heroTitle;

  /// No description provided for @heroSeatsFree.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No seats free nearby right now} =1{1 place nearby has seats free} other{{count} places nearby have seats free}}'**
  String heroSeatsFree(int count);

  /// No description provided for @saveTooltip.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveTooltip;

  /// No description provided for @unsaveTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove from saved'**
  String get unsaveTooltip;

  /// No description provided for @savedTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved spots'**
  String get savedTitle;

  /// No description provided for @savedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Places you hearted. For a seats-free alert, open one and tap Notify me.'**
  String get savedSubtitle;

  /// No description provided for @savedEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing saved yet'**
  String get savedEmptyTitle;

  /// No description provided for @savedEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart on a restaurant to keep it here.'**
  String get savedEmptyBody;

  /// No description provided for @savedExplore.
  ///
  /// In en, this message translates to:
  /// **'Find places'**
  String get savedExplore;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @shareCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied! Paste it in LINE, Messenger or anywhere.'**
  String get shareCopied;

  /// No description provided for @shareRestaurantText.
  ///
  /// In en, this message translates to:
  /// **'{name} on MachiNow: {status} right now ({area}).\nDirections: {link}'**
  String shareRestaurantText(
    String area,
    String link,
    String name,
    String status,
  );

  /// No description provided for @inviteTitle.
  ///
  /// In en, this message translates to:
  /// **'Not on MachiNow yet'**
  String get inviteTitle;

  /// No description provided for @inviteBody.
  ///
  /// In en, this message translates to:
  /// **'Know the owner? Invite them, so everyone can see live seats before going.'**
  String get inviteBody;

  /// No description provided for @inviteButton.
  ///
  /// In en, this message translates to:
  /// **'Invite them'**
  String get inviteButton;

  /// No description provided for @inviteText.
  ///
  /// In en, this message translates to:
  /// **'Hi {name}! Join MachiNow so hungry people nearby can see when you have seats free. It\'s free and takes 2 minutes.'**
  String inviteText(String name);

  /// No description provided for @staffShareStatus.
  ///
  /// In en, this message translates to:
  /// **'Share our status'**
  String get staffShareStatus;

  /// No description provided for @staffShareText.
  ///
  /// In en, this message translates to:
  /// **'{name}: {status} right now! Come by 🍛\n{link}'**
  String staffShareText(String link, String name, String status);

  /// No description provided for @photoAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a cover photo'**
  String get photoAdd;

  /// No description provided for @photoChange.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get photoChange;

  /// No description provided for @photoRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get photoRemove;

  /// No description provided for @photoHint.
  ///
  /// In en, this message translates to:
  /// **'A bright photo of your food or shop front. It shows on your card.'**
  String get photoHint;

  /// No description provided for @photoTooBig.
  ///
  /// In en, this message translates to:
  /// **'That photo is too big. Try another one.'**
  String get photoTooBig;

  /// No description provided for @photoFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open that photo.'**
  String get photoFailed;

  /// No description provided for @coverPhoto.
  ///
  /// In en, this message translates to:
  /// **'Cover photo'**
  String get coverPhoto;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'Match phone'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// No description provided for @settingsSeatAlerts.
  ///
  /// In en, this message translates to:
  /// **'Seats-free alerts'**
  String get settingsSeatAlerts;

  /// No description provided for @settingsSeatAlertsBody.
  ///
  /// In en, this message translates to:
  /// **'For restaurants where you tapped Notify me, while MachiNow is open.'**
  String get settingsSeatAlertsBody;

  /// No description provided for @settingsLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get settingsLocation;

  /// No description provided for @settingsLocationOn.
  ///
  /// In en, this message translates to:
  /// **'Using your location'**
  String get settingsLocationOn;

  /// No description provided for @settingsLocationOff.
  ///
  /// In en, this message translates to:
  /// **'Using Shibuya Station'**
  String get settingsLocationOff;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get settingsPrivacy;

  /// No description provided for @settingsWhatWeStore.
  ///
  /// In en, this message translates to:
  /// **'What we store'**
  String get settingsWhatWeStore;

  /// No description provided for @settingsWhatWeStoreBody.
  ///
  /// In en, this message translates to:
  /// **'No account needed. Everything stays on this phone: saved restaurants and settings. Your location is only used to measure distance. It is never saved or sent.'**
  String get settingsWhatWeStoreBody;

  /// No description provided for @settingsDeleteData.
  ///
  /// In en, this message translates to:
  /// **'Delete my data'**
  String get settingsDeleteData;

  /// No description provided for @deleteDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your data?'**
  String get deleteDataTitle;

  /// No description provided for @deleteDataBody.
  ///
  /// In en, this message translates to:
  /// **'This removes your saved restaurants and settings from this phone. Your restaurant, if you run one, stays.'**
  String get deleteDataBody;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @dataDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your data was deleted'**
  String get dataDeleted;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsVersion;

  /// No description provided for @settingsLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open-source licenses'**
  String get settingsLicenses;

  /// No description provided for @settingsTellFriend.
  ///
  /// In en, this message translates to:
  /// **'Tell a friend about MachiNow'**
  String get settingsTellFriend;

  /// No description provided for @tellFriendText.
  ///
  /// In en, this message translates to:
  /// **'I use MachiNow to see which restaurants nearby have seats free right now. Try it!'**
  String get tellFriendText;

  /// No description provided for @settingsSamples.
  ///
  /// In en, this message translates to:
  /// **'Sample restaurants'**
  String get settingsSamples;

  /// No description provided for @pendingReview.
  ///
  /// In en, this message translates to:
  /// **'Pending review'**
  String get pendingReview;

  /// No description provided for @reportShop.
  ///
  /// In en, this message translates to:
  /// **'Report this shop'**
  String get reportShop;

  /// No description provided for @reportTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s wrong?'**
  String get reportTitle;

  /// No description provided for @reportFake.
  ///
  /// In en, this message translates to:
  /// **'It\'s fake or doesn\'t exist'**
  String get reportFake;

  /// No description provided for @reportWrongPlace.
  ///
  /// In en, this message translates to:
  /// **'Wrong location or details'**
  String get reportWrongPlace;

  /// No description provided for @reportWrongStatus.
  ///
  /// In en, this message translates to:
  /// **'Seat status is often wrong'**
  String get reportWrongStatus;

  /// No description provided for @reportOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get reportOther;

  /// No description provided for @reportSend.
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get reportSend;

  /// No description provided for @reportThanks.
  ///
  /// In en, this message translates to:
  /// **'Thanks. We\'ll check this shop.'**
  String get reportThanks;

  /// No description provided for @reportAlready.
  ///
  /// In en, this message translates to:
  /// **'You already reported this shop.'**
  String get reportAlready;

  /// No description provided for @reportPrivate.
  ///
  /// In en, this message translates to:
  /// **'Reports are anonymous. The shop never sees who sent one.'**
  String get reportPrivate;

  /// No description provided for @reportNoteRequired.
  ///
  /// In en, this message translates to:
  /// **'Tell us what\'s wrong'**
  String get reportNoteRequired;

  /// No description provided for @reportNoteOptional.
  ///
  /// In en, this message translates to:
  /// **'Add details (optional)'**
  String get reportNoteOptional;

  /// No description provided for @reportNoteHint.
  ///
  /// In en, this message translates to:
  /// **'For example: it closed last month, or the photos are from another shop'**
  String get reportNoteHint;

  /// No description provided for @reportNoteMissing.
  ///
  /// In en, this message translates to:
  /// **'Please tell us what\'s wrong.'**
  String get reportNoteMissing;

  /// No description provided for @reportNoteTooLong.
  ///
  /// In en, this message translates to:
  /// **'Please keep it under 300 characters.'**
  String get reportNoteTooLong;

  /// No description provided for @reportNoteHasLink.
  ///
  /// In en, this message translates to:
  /// **'Please remove links. Describe the problem in words.'**
  String get reportNoteHasLink;

  /// No description provided for @modWarnOwner.
  ///
  /// In en, this message translates to:
  /// **'Warn the owner'**
  String get modWarnOwner;

  /// No description provided for @modWarnHelp.
  ///
  /// In en, this message translates to:
  /// **'The owner sees this at the top of their shop screen until they tap Got it.'**
  String get modWarnHelp;

  /// No description provided for @modWarnLabel.
  ///
  /// In en, this message translates to:
  /// **'Message to the owner'**
  String get modWarnLabel;

  /// No description provided for @modWarnEmpty.
  ///
  /// In en, this message translates to:
  /// **'Write a message for the owner.'**
  String get modWarnEmpty;

  /// No description provided for @modWarnSend.
  ///
  /// In en, this message translates to:
  /// **'Send warning'**
  String get modWarnSend;

  /// No description provided for @modWarnSent.
  ///
  /// In en, this message translates to:
  /// **'Warning sent to the owner.'**
  String get modWarnSent;

  /// No description provided for @modHide.
  ///
  /// In en, this message translates to:
  /// **'Hide from customers'**
  String get modHide;

  /// No description provided for @modHideTitle.
  ///
  /// In en, this message translates to:
  /// **'Hide {name}?'**
  String modHideTitle(String name);

  /// No description provided for @modHideBody.
  ///
  /// In en, this message translates to:
  /// **'Customers won\'t see this shop until you approve it again in Shop review.'**
  String get modHideBody;

  /// No description provided for @modHidden.
  ///
  /// In en, this message translates to:
  /// **'Shop hidden. It\'s back in Shop review.'**
  String get modHidden;

  /// No description provided for @modHiddenTag.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get modHiddenTag;

  /// No description provided for @modDismiss.
  ///
  /// In en, this message translates to:
  /// **'Shop is fine: dismiss reports'**
  String get modDismiss;

  /// No description provided for @modDismissed.
  ///
  /// In en, this message translates to:
  /// **'Reports dismissed.'**
  String get modDismissed;

  /// No description provided for @modDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete shop'**
  String get modDelete;

  /// No description provided for @modDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String modDeleteTitle(String name);

  /// No description provided for @modDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'The shop, its photo, reports and warnings are removed for good. This can\'t be undone.'**
  String get modDeleteBody;

  /// No description provided for @modDeleted.
  ///
  /// In en, this message translates to:
  /// **'Shop deleted.'**
  String get modDeleted;

  /// No description provided for @modReportCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 report} other{{count} reports}}'**
  String modReportCount(int count);

  /// No description provided for @modReportsLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 report} other{{count} reports}}'**
  String modReportsLabel(int count);

  /// No description provided for @modWarnedTimes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Warned once} other{Warned {count} times}}'**
  String modWarnedTimes(int count);

  /// No description provided for @modWarningSeen.
  ///
  /// In en, this message translates to:
  /// **'Seen'**
  String get modWarningSeen;

  /// No description provided for @modWarningUnseen.
  ///
  /// In en, this message translates to:
  /// **'Not seen yet'**
  String get modWarningUnseen;

  /// No description provided for @modSuggestFake.
  ///
  /// In en, this message translates to:
  /// **'Customers told us your shop may not be real or may have closed. Please check your details are correct, or your shop may be removed from MachiNow.'**
  String get modSuggestFake;

  /// No description provided for @modSuggestWrongPlace.
  ///
  /// In en, this message translates to:
  /// **'Customers told us your location or details are wrong. Please fix them in your shop settings.'**
  String get modSuggestWrongPlace;

  /// No description provided for @modSuggestWrongStatus.
  ///
  /// In en, this message translates to:
  /// **'Customers told us your seat status is often wrong. Please keep it up to date so people aren\'t turned away.'**
  String get modSuggestWrongStatus;

  /// No description provided for @modSuggestOther.
  ///
  /// In en, this message translates to:
  /// **'We received reports about your shop. Please check your details and service. Repeated reports may lead to your shop being hidden.'**
  String get modSuggestOther;

  /// No description provided for @ownerWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Message from the MachiNow team'**
  String get ownerWarningTitle;

  /// No description provided for @ownerWarningHelp.
  ///
  /// In en, this message translates to:
  /// **'Questions? Write to us from Help > Report a problem.'**
  String get ownerWarningHelp;

  /// No description provided for @ownerWarningOk.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get ownerWarningOk;

  /// No description provided for @setupMissing.
  ///
  /// In en, this message translates to:
  /// **'Some required details are missing. Check the fields marked in red.'**
  String get setupMissing;

  /// No description provided for @photoRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get photoRequired;

  /// No description provided for @photoRequiredMissing.
  ///
  /// In en, this message translates to:
  /// **'Required: add a photo to send for review'**
  String get photoRequiredMissing;

  /// No description provided for @postNeedsPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add a photo to post. Every post on the Feed has one.'**
  String get postNeedsPhoto;

  /// No description provided for @postPhotoRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get postPhotoRequired;

  /// No description provided for @moreOptions.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get moreOptions;

  /// No description provided for @welcomeHeadline.
  ///
  /// In en, this message translates to:
  /// **'Live seats at Nepali and Indian spots near you'**
  String get welcomeHeadline;

  /// No description provided for @roleHungry.
  ///
  /// In en, this message translates to:
  /// **'I\'m hungry'**
  String get roleHungry;

  /// No description provided for @roleHungryBody.
  ///
  /// In en, this message translates to:
  /// **'Find a place with seats free now'**
  String get roleHungryBody;

  /// No description provided for @roleOwner.
  ///
  /// In en, this message translates to:
  /// **'I run a restaurant'**
  String get roleOwner;

  /// No description provided for @roleOwnerBody.
  ///
  /// In en, this message translates to:
  /// **'Tell nearby customers you have seats'**
  String get roleOwnerBody;

  /// No description provided for @roleSwitchLater.
  ///
  /// In en, this message translates to:
  /// **'You can switch any time in Settings.'**
  String get roleSwitchLater;

  /// No description provided for @settingsRole.
  ///
  /// In en, this message translates to:
  /// **'Using MachiNow as'**
  String get settingsRole;

  /// No description provided for @roleCustomerName.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get roleCustomerName;

  /// No description provided for @roleOwnerName.
  ///
  /// In en, this message translates to:
  /// **'Restaurant owner'**
  String get roleOwnerName;

  /// No description provided for @switchToOwner.
  ///
  /// In en, this message translates to:
  /// **'Switch to restaurant owner'**
  String get switchToOwner;

  /// No description provided for @switchToCustomer.
  ///
  /// In en, this message translates to:
  /// **'Switch to customer'**
  String get switchToCustomer;

  /// No description provided for @ownerHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'MachiNow for restaurants'**
  String get ownerHomeTitle;

  /// No description provided for @verifyPanelTitle.
  ///
  /// In en, this message translates to:
  /// **'So we can check you\'re real'**
  String get verifyPanelTitle;

  /// No description provided for @verifyPanelBody.
  ///
  /// In en, this message translates to:
  /// **'The MachiNow team uses these to check your shop. Your phone number stays private unless you choose to show it. We call once or match your Google Maps listing, then your shop goes live.'**
  String get verifyPanelBody;

  /// No description provided for @shopPhone.
  ///
  /// In en, this message translates to:
  /// **'Shop phone number'**
  String get shopPhone;

  /// No description provided for @enterPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a phone number we can call'**
  String get enterPhone;

  /// No description provided for @mapsLinkLabel.
  ///
  /// In en, this message translates to:
  /// **'Google Maps link (optional)'**
  String get mapsLinkLabel;

  /// No description provided for @mapsLinkHint.
  ///
  /// In en, this message translates to:
  /// **'In Google Maps: Share → Copy link'**
  String get mapsLinkHint;

  /// No description provided for @mapsLinkInvalid.
  ///
  /// In en, this message translates to:
  /// **'Paste a Google Maps link'**
  String get mapsLinkInvalid;

  /// No description provided for @sentForReview.
  ///
  /// In en, this message translates to:
  /// **'Sent for review. You\'ll go live once we check it.'**
  String get sentForReview;

  /// No description provided for @pendingBody.
  ///
  /// In en, this message translates to:
  /// **'Customers can\'t see your shop yet. We check new shops within 1–2 days. You can get everything ready meanwhile.'**
  String get pendingBody;

  /// No description provided for @notApproved.
  ///
  /// In en, this message translates to:
  /// **'Not approved'**
  String get notApproved;

  /// No description provided for @rejectedBody.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t confirm this shop. Check the phone number and Maps link in Edit setup and save to send it again.'**
  String get rejectedBody;

  /// No description provided for @adminSection.
  ///
  /// In en, this message translates to:
  /// **'MachiNow team'**
  String get adminSection;

  /// No description provided for @adminReview.
  ///
  /// In en, this message translates to:
  /// **'Review new shops'**
  String get adminReview;

  /// No description provided for @adminReviewBody.
  ///
  /// In en, this message translates to:
  /// **'Preview only. At launch only your admin account sees this.'**
  String get adminReviewBody;

  /// No description provided for @adminEmpty.
  ///
  /// In en, this message translates to:
  /// **'No shops waiting. New sign-ups show up here.'**
  String get adminEmpty;

  /// No description provided for @adminPendingCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 shop waiting} other{{count} shops waiting}}'**
  String adminPendingCount(int count);

  /// No description provided for @adminCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get adminCall;

  /// No description provided for @adminOpenMaps.
  ///
  /// In en, this message translates to:
  /// **'Their Maps link'**
  String get adminOpenMaps;

  /// No description provided for @adminPinMap.
  ///
  /// In en, this message translates to:
  /// **'Their pin'**
  String get adminPinMap;

  /// No description provided for @adminApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get adminApprove;

  /// No description provided for @adminReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get adminReject;

  /// No description provided for @adminApproved.
  ///
  /// In en, this message translates to:
  /// **'{name} is live'**
  String adminApproved(String name);

  /// No description provided for @adminRejected.
  ///
  /// In en, this message translates to:
  /// **'{name} was rejected'**
  String adminRejected(String name);

  /// No description provided for @adminSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Signed up {ago}'**
  String adminSubmitted(String ago);

  /// No description provided for @adminNoMapsLink.
  ///
  /// In en, this message translates to:
  /// **'No Maps link given'**
  String get adminNoMapsLink;

  /// No description provided for @adminChecklist.
  ///
  /// In en, this message translates to:
  /// **'Check: the phone is answered as this shop, the name and address match Google Maps, and the pin is at the shop.'**
  String get adminChecklist;

  /// No description provided for @sortNearestShort.
  ///
  /// In en, this message translates to:
  /// **'Nearest'**
  String get sortNearestShort;

  /// No description provided for @sortSeatsFreeShort.
  ///
  /// In en, this message translates to:
  /// **'Free first'**
  String get sortSeatsFreeShort;

  /// No description provided for @exploreNoSignIn.
  ///
  /// In en, this message translates to:
  /// **'Explore without signing in'**
  String get exploreNoSignIn;

  /// No description provided for @logInOrSignUp.
  ///
  /// In en, this message translates to:
  /// **'Log in or sign up'**
  String get logInOrSignUp;

  /// No description provided for @customerAccountWhy.
  ///
  /// In en, this message translates to:
  /// **'No account needed. An account keeps your saved spots on every phone, and you\'ll need one to reserve a seat later.'**
  String get customerAccountWhy;

  /// No description provided for @ownerSignUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up your restaurant'**
  String get ownerSignUp;

  /// No description provided for @ownerLogIn.
  ///
  /// In en, this message translates to:
  /// **'I already have an account: log in'**
  String get ownerLogIn;

  /// No description provided for @ownerAccountWhy.
  ///
  /// In en, this message translates to:
  /// **'Owners sign in so only you can change your shop\'s status.'**
  String get ownerAccountWhy;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @signUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get signUpTitle;

  /// No description provided for @logInTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get logInTitle;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @continueWithApple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get continueWithApple;

  /// No description provided for @continueWithLine.
  ///
  /// In en, this message translates to:
  /// **'Continue with LINE'**
  String get continueWithLine;

  /// No description provided for @continueWithEmail.
  ///
  /// In en, this message translates to:
  /// **'Continue with email'**
  String get continueWithEmail;

  /// No description provided for @haveAccountLogIn.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Log in'**
  String get haveAccountLogIn;

  /// No description provided for @newHereSignUp.
  ///
  /// In en, this message translates to:
  /// **'New here? Sign up'**
  String get newHereSignUp;

  /// No description provided for @authPreviewNote.
  ///
  /// In en, this message translates to:
  /// **'Preview: no real sign-in yet. It connects to Firebase at launch, and we never see your password.'**
  String get authPreviewNote;

  /// No description provided for @signedInPreview.
  ///
  /// In en, this message translates to:
  /// **'Signed in with {provider} (preview)'**
  String signedInPreview(String provider);

  /// No description provided for @settingsAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccount;

  /// No description provided for @notSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Not signed in'**
  String get notSignedIn;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOut;

  /// No description provided for @providerEmail.
  ///
  /// In en, this message translates to:
  /// **'email'**
  String get providerEmail;

  /// No description provided for @adminSeats.
  ///
  /// In en, this message translates to:
  /// **'{count} seats'**
  String adminSeats(int count);

  /// No description provided for @appTagLive.
  ///
  /// In en, this message translates to:
  /// **'TOKYO'**
  String get appTagLive;

  /// No description provided for @settingsPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get settingsPrivacyPolicy;

  /// No description provided for @settingsTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get settingsTerms;

  /// No description provided for @signedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {account}'**
  String signedInAs(String account);

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password (8+ characters)'**
  String get passwordLabel;

  /// No description provided for @createAccountAction.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccountAction;

  /// No description provided for @logInAction.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get logInAction;

  /// No description provided for @authLiveNote.
  ///
  /// In en, this message translates to:
  /// **'Sign-in runs on Google Firebase. MachiNow never sees your Google password.'**
  String get authLiveNote;

  /// No description provided for @signInWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Email or password is wrong.'**
  String get signInWrongPassword;

  /// No description provided for @signInEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'That email already has an account. Log in instead.'**
  String get signInEmailInUse;

  /// No description provided for @signInWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters.'**
  String get signInWeakPassword;

  /// No description provided for @signInBadEmail.
  ///
  /// In en, this message translates to:
  /// **'That email doesn\'t look right.'**
  String get signInBadEmail;

  /// No description provided for @signInNetwork.
  ///
  /// In en, this message translates to:
  /// **'No connection. Try again.'**
  String get signInNetwork;

  /// No description provided for @signInOther.
  ///
  /// In en, this message translates to:
  /// **'Sign-in didn\'t work. Try again.'**
  String get signInOther;

  /// No description provided for @helpEmailUs.
  ///
  /// In en, this message translates to:
  /// **'Email us: {email}'**
  String helpEmailUs(String email);

  /// No description provided for @adminReviewBodyLive.
  ///
  /// In en, this message translates to:
  /// **'Only your admin account sees this.'**
  String get adminReviewBodyLive;

  /// No description provided for @settingsWhatWeStoreBodyLive.
  ///
  /// In en, this message translates to:
  /// **'No sign-in needed. Saved restaurants and settings stay on this device. Your location is only used to measure distance and is never sent. Shop owners\' details are stored on our server.'**
  String get settingsWhatWeStoreBodyLive;

  /// No description provided for @inboxShopReports.
  ///
  /// In en, this message translates to:
  /// **'Shop reports'**
  String get inboxShopReports;

  /// No description provided for @inboxMessages.
  ///
  /// In en, this message translates to:
  /// **'Help messages'**
  String get inboxMessages;

  /// No description provided for @inboxReply.
  ///
  /// In en, this message translates to:
  /// **'Reply to {email}'**
  String inboxReply(String email);

  /// No description provided for @inboxUnknownShop.
  ///
  /// In en, this message translates to:
  /// **'A shop that\'s no longer listed'**
  String get inboxUnknownShop;

  /// No description provided for @insightsLiveNote.
  ///
  /// In en, this message translates to:
  /// **'Counts from every customer, updated about once a minute.'**
  String get insightsLiveNote;

  /// No description provided for @noShopsYetTitle.
  ///
  /// In en, this message translates to:
  /// **'No restaurants yet'**
  String get noShopsYetTitle;

  /// No description provided for @noShopsYetBody.
  ///
  /// In en, this message translates to:
  /// **'MachiNow is just starting. Shops appear here as they join. Run a restaurant? Switch to owner in Settings.'**
  String get noShopsYetBody;

  /// No description provided for @postNotApproved.
  ///
  /// In en, this message translates to:
  /// **'You can post once MachiNow has approved your shop.'**
  String get postNotApproved;

  /// No description provided for @sendFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send. Check your connection and try again.'**
  String get sendFailed;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Removes your sign-in, your restaurant, its photos, posts and insights'**
  String get deleteAccountSubtitle;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountBody.
  ///
  /// In en, this message translates to:
  /// **'Your restaurant, its photos, posts and insights are removed for good, then your sign-in. This can\'t be undone. Messages you sent to the MachiNow team stay with the team.'**
  String get deleteAccountBody;

  /// No description provided for @deleteAccountGoogleNote.
  ///
  /// In en, this message translates to:
  /// **'To be sure it\'s you, you\'ll be asked to sign in once more.'**
  String get deleteAccountGoogleNote;

  /// No description provided for @deleteAccountPassword.
  ///
  /// In en, this message translates to:
  /// **'Your password'**
  String get deleteAccountPassword;

  /// No description provided for @deleteAccountDone.
  ///
  /// In en, this message translates to:
  /// **'Your account was deleted'**
  String get deleteAccountDone;

  /// No description provided for @signInDifferentAccount.
  ///
  /// In en, this message translates to:
  /// **'That was a different account. Sign in with the account you want to delete.'**
  String get signInDifferentAccount;

  /// No description provided for @resultsNearestYou.
  ///
  /// In en, this message translates to:
  /// **'Nearest to you first'**
  String get resultsNearestYou;

  /// No description provided for @resultsNearestShibuya.
  ///
  /// In en, this message translates to:
  /// **'Nearest to Shibuya first'**
  String get resultsNearestShibuya;

  /// No description provided for @resultsFreeFirst.
  ///
  /// In en, this message translates to:
  /// **'Seats free first, then nearest'**
  String get resultsFreeFirst;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Clear filter} other{Clear {count} filters}}'**
  String clearFilters(int count);

  /// No description provided for @filterUnder1000.
  ///
  /// In en, this message translates to:
  /// **'Under ¥1,000'**
  String get filterUnder1000;

  /// No description provided for @filterLateNight.
  ///
  /// In en, this message translates to:
  /// **'Late night'**
  String get filterLateNight;

  /// No description provided for @filterNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No restaurant matches this yet'**
  String get filterNoMatch;

  /// No description provided for @moreTags.
  ///
  /// In en, this message translates to:
  /// **'+{count}'**
  String moreTags(int count);

  /// No description provided for @locating.
  ///
  /// In en, this message translates to:
  /// **'Finding you…'**
  String get locating;

  /// No description provided for @youAreNear.
  ///
  /// In en, this message translates to:
  /// **'You\'re near {area}'**
  String youAreNear(String area);

  /// No description provided for @updateLocation.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get updateLocation;

  /// No description provided for @locationFound.
  ///
  /// In en, this message translates to:
  /// **'Distances are now measured from you.'**
  String get locationFound;

  /// No description provided for @locationFoundNear.
  ///
  /// In en, this message translates to:
  /// **'Distances are now measured from you, near {area}.'**
  String locationFoundNear(String area);

  /// No description provided for @locationDenied.
  ///
  /// In en, this message translates to:
  /// **'Location wasn\'t allowed, so distances are still from Shibuya Station.'**
  String get locationDenied;

  /// No description provided for @locationBlockedWeb.
  ///
  /// In en, this message translates to:
  /// **'Your browser blocks location for MachiNow. Allow it in the site settings next to the address bar, then try again.'**
  String get locationBlockedWeb;

  /// No description provided for @locationBlockedApp.
  ///
  /// In en, this message translates to:
  /// **'Location is blocked for MachiNow. Allow it in your phone\'s settings, then try again.'**
  String get locationBlockedApp;

  /// No description provided for @locationNotFound.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t find your location. Distances are still from Shibuya Station.'**
  String get locationNotFound;

  /// No description provided for @locationNotUpdated.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update your location. Using the last one.'**
  String get locationNotUpdated;

  /// No description provided for @distanceFromYou.
  ///
  /// In en, this message translates to:
  /// **'{distance} from you'**
  String distanceFromYou(String distance);

  /// No description provided for @distanceFromYouWalk.
  ///
  /// In en, this message translates to:
  /// **'{distance} · {minutes} min walk from you'**
  String distanceFromYouWalk(String distance, int minutes);

  /// No description provided for @distanceFromShibuya.
  ///
  /// In en, this message translates to:
  /// **'{distance} from Shibuya'**
  String distanceFromShibuya(String distance);

  /// No description provided for @distanceFromShibuyaWalk.
  ///
  /// In en, this message translates to:
  /// **'{distance} · {minutes} min walk from Shibuya'**
  String distanceFromShibuyaWalk(String distance, int minutes);

  /// No description provided for @directionsNote.
  ///
  /// In en, this message translates to:
  /// **'Opens Google Maps in a new tab.'**
  String get directionsNote;

  /// No description provided for @directionsNoteApp.
  ///
  /// In en, this message translates to:
  /// **'Opens your maps app.'**
  String get directionsNoteApp;

  /// No description provided for @directionsNoteShibuya.
  ///
  /// In en, this message translates to:
  /// **'The route starts from where you are, not from Shibuya.'**
  String get directionsNoteShibuya;

  /// No description provided for @notifyOn.
  ///
  /// In en, this message translates to:
  /// **'Alert on'**
  String get notifyOn;

  /// No description provided for @savedToast.
  ///
  /// In en, this message translates to:
  /// **'{name} saved'**
  String savedToast(String name);

  /// No description provided for @unsavedToast.
  ///
  /// In en, this message translates to:
  /// **'{name} removed from saved'**
  String unsavedToast(String name);

  /// No description provided for @stoppedNotifying.
  ///
  /// In en, this message translates to:
  /// **'Alert off for {name}'**
  String stoppedNotifying(String name);

  /// No description provided for @notifyButOff.
  ///
  /// In en, this message translates to:
  /// **'Seats-free alerts are turned off in Settings.'**
  String get notifyButOff;

  /// No description provided for @turnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get turnOn;

  /// No description provided for @notifyNote.
  ///
  /// In en, this message translates to:
  /// **'Alerts only reach you while MachiNow is open.'**
  String get notifyNote;

  /// No description provided for @savedAlertsOnly.
  ///
  /// In en, this message translates to:
  /// **'Alerts on, not saved'**
  String get savedAlertsOnly;

  /// No description provided for @infoTitle.
  ///
  /// In en, this message translates to:
  /// **'Before you go'**
  String get infoTitle;

  /// No description provided for @infoAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get infoAddress;

  /// No description provided for @infoHours.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get infoHours;

  /// No description provided for @infoPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get infoPhone;

  /// No description provided for @infoPrice.
  ///
  /// In en, this message translates to:
  /// **'Price per person'**
  String get infoPrice;

  /// No description provided for @infoMenu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get infoMenu;

  /// No description provided for @infoClosedOn.
  ///
  /// In en, this message translates to:
  /// **'Closed {days}'**
  String infoClosedOn(String days);

  /// No description provided for @infoClosedToday.
  ///
  /// In en, this message translates to:
  /// **'Closed today'**
  String get infoClosedToday;

  /// No description provided for @infoMissing.
  ///
  /// In en, this message translates to:
  /// **'Not added by the restaurant yet: {items}.'**
  String infoMissing(String items);

  /// No description provided for @infoMenuNote.
  ///
  /// In en, this message translates to:
  /// **'Prices are set by the restaurant and may change.'**
  String get infoMenuNote;

  /// No description provided for @busyLegendBusy.
  ///
  /// In en, this message translates to:
  /// **'Usually busy'**
  String get busyLegendBusy;

  /// No description provided for @busyLegendQuiet.
  ///
  /// In en, this message translates to:
  /// **'Usually quieter'**
  String get busyLegendQuiet;

  /// No description provided for @busyLegendNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get busyLegendNow;

  /// No description provided for @busyLegendSource.
  ///
  /// In en, this message translates to:
  /// **'Hours the restaurant told us are busy, not live numbers.'**
  String get busyLegendSource;

  /// No description provided for @demoTag.
  ///
  /// In en, this message translates to:
  /// **'Demo'**
  String get demoTag;

  /// No description provided for @demoNote.
  ///
  /// In en, this message translates to:
  /// **'This is a made-up restaurant used to show how MachiNow works.'**
  String get demoNote;

  /// No description provided for @adminMarkDemo.
  ///
  /// In en, this message translates to:
  /// **'Mark as demo'**
  String get adminMarkDemo;

  /// No description provided for @adminUnmarkDemo.
  ///
  /// In en, this message translates to:
  /// **'Remove demo label'**
  String get adminUnmarkDemo;

  /// No description provided for @feedRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get feedRefresh;

  /// No description provided for @feedUpToDate.
  ///
  /// In en, this message translates to:
  /// **'The Feed is up to date.'**
  String get feedUpToDate;

  /// No description provided for @feedRefreshFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t refresh. Check your connection and try again.'**
  String get feedRefreshFailed;

  /// No description provided for @ownerIntroFree.
  ///
  /// In en, this message translates to:
  /// **'Free for restaurants. No card needed.'**
  String get ownerIntroFree;

  /// No description provided for @ownerIntroHow.
  ///
  /// In en, this message translates to:
  /// **'How to get your shop on MachiNow'**
  String get ownerIntroHow;

  /// No description provided for @ownerIntroStep1.
  ///
  /// In en, this message translates to:
  /// **'Create an account, so only you can change your shop'**
  String get ownerIntroStep1;

  /// No description provided for @ownerIntroStep2.
  ///
  /// In en, this message translates to:
  /// **'Add your shop, with photos of your business permit and shop front'**
  String get ownerIntroStep2;

  /// No description provided for @ownerIntroStep3.
  ///
  /// In en, this message translates to:
  /// **'We check it\'s really yours, usually within 1–2 days'**
  String get ownerIntroStep3;

  /// No description provided for @ownerIntroStep4.
  ///
  /// In en, this message translates to:
  /// **'Go live and update your seats with one tap'**
  String get ownerIntroStep4;

  /// No description provided for @setupCustomerInfo.
  ///
  /// In en, this message translates to:
  /// **'For your shop\'s page (optional)'**
  String get setupCustomerInfo;

  /// No description provided for @setupCustomerInfoBody.
  ///
  /// In en, this message translates to:
  /// **'Customers see this before they decide to come.'**
  String get setupCustomerInfoBody;

  /// No description provided for @setupAddress.
  ///
  /// In en, this message translates to:
  /// **'Street address'**
  String get setupAddress;

  /// No description provided for @setupAddressHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 1-2-3 Oyamacho, Itabashi-ku'**
  String get setupAddressHint;

  /// No description provided for @setupNoLinks.
  ///
  /// In en, this message translates to:
  /// **'Words only, no links please.'**
  String get setupNoLinks;

  /// No description provided for @setupOpens.
  ///
  /// In en, this message translates to:
  /// **'Opens'**
  String get setupOpens;

  /// No description provided for @setupCloses.
  ///
  /// In en, this message translates to:
  /// **'Closes'**
  String get setupCloses;

  /// No description provided for @setupBreak.
  ///
  /// In en, this message translates to:
  /// **'We close between lunch and dinner'**
  String get setupBreak;

  /// No description provided for @setupBreakStarts.
  ///
  /// In en, this message translates to:
  /// **'Break starts'**
  String get setupBreakStarts;

  /// No description provided for @setupBreakEnds.
  ///
  /// In en, this message translates to:
  /// **'Break ends'**
  String get setupBreakEnds;

  /// No description provided for @setupHoursInvalid.
  ///
  /// In en, this message translates to:
  /// **'Check the hours: each time must be later than the one before.'**
  String get setupHoursInvalid;

  /// No description provided for @setupClosedOn.
  ///
  /// In en, this message translates to:
  /// **'Closed on'**
  String get setupClosedOn;

  /// No description provided for @setupMenu.
  ///
  /// In en, this message translates to:
  /// **'Short menu, one dish per line'**
  String get setupMenu;

  /// No description provided for @setupMenuHint.
  ///
  /// In en, this message translates to:
  /// **'Chicken momo ¥800\nThali set ¥1,200'**
  String get setupMenuHint;

  /// No description provided for @setupMenuTooLong.
  ///
  /// In en, this message translates to:
  /// **'Up to {lines} dishes, please.'**
  String setupMenuTooLong(int lines);

  /// No description provided for @setupShowPhone.
  ///
  /// In en, this message translates to:
  /// **'Show our phone number to customers'**
  String get setupShowPhone;

  /// No description provided for @setupNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save. Check your connection and try again.'**
  String get setupNotSaved;

  /// No description provided for @notSetTime.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSetTime;

  /// No description provided for @closedOpensToday.
  ///
  /// In en, this message translates to:
  /// **'Closed right now. Opens at {time}.'**
  String closedOpensToday(String time);

  /// No description provided for @closedOpensTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Closed right now. Opens tomorrow at {time}.'**
  String closedOpensTomorrow(String time);

  /// No description provided for @closedOpensOn.
  ///
  /// In en, this message translates to:
  /// **'Closed right now. Opens {day} at {time}.'**
  String closedOpensOn(String day, String time);

  /// No description provided for @saveWaiting.
  ///
  /// In en, this message translates to:
  /// **'No answer from the server yet. Keep the app open: this is sent as soon as you\'re connected.'**
  String get saveWaiting;

  /// No description provided for @statusNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Not saved. Customers still see your last status. Try again.'**
  String get statusNotSaved;

  /// No description provided for @outsideHoursWarning.
  ///
  /// In en, this message translates to:
  /// **'It is outside the opening hours you posted, so customers see \"Closed\". If you are open now, change the hours in Edit setup.'**
  String get outsideHoursWarning;

  /// No description provided for @shopChangedMeanwhile.
  ///
  /// In en, this message translates to:
  /// **'The shop just changed its details. Check them again before you approve.'**
  String get shopChangedMeanwhile;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ja'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ja':
      return AppLocalizationsJa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
