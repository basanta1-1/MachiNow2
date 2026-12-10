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

  /// No description provided for @modeCustomer.
  ///
  /// In en, this message translates to:
  /// **'Find a table'**
  String get modeCustomer;

  /// No description provided for @modeStaff.
  ///
  /// In en, this message translates to:
  /// **'Restaurant staff'**
  String get modeStaff;

  /// No description provided for @languageToggle.
  ///
  /// In en, this message translates to:
  /// **'日本語'**
  String get languageToggle;

  /// No description provided for @languageToggleTooltip.
  ///
  /// In en, this message translates to:
  /// **'Change language'**
  String get languageToggleTooltip;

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

  /// No description provided for @filterFollowing.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get filterFollowing;

  /// No description provided for @resultsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 restaurant nearby} other{{count} restaurants nearby}}'**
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

  /// No description provided for @yourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get yourName;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @hiName.
  ///
  /// In en, this message translates to:
  /// **'Hi, {name}'**
  String hiName(String name);

  /// No description provided for @distancesFromYou.
  ///
  /// In en, this message translates to:
  /// **'Distances from your location'**
  String get distancesFromYou;

  /// No description provided for @distancesFromShibuya.
  ///
  /// In en, this message translates to:
  /// **'Distances from Shibuya Station'**
  String get distancesFromShibuya;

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
  /// **'Try another dish or clear the filter.'**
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

  /// No description provided for @distanceWalk.
  ///
  /// In en, this message translates to:
  /// **'{distance} · {minutes} min'**
  String distanceWalk(String distance, int minutes);

  /// No description provided for @aboutWalk.
  ///
  /// In en, this message translates to:
  /// **'about {minutes} min walk'**
  String aboutWalk(int minutes);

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

  /// No description provided for @following.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get following;

  /// No description provided for @stoppedFollowing.
  ///
  /// In en, this message translates to:
  /// **'Stopped following {name}'**
  String stoppedFollowing(String name);

  /// No description provided for @willNotify.
  ///
  /// In en, this message translates to:
  /// **'We\'ll tell you when {name} has seats free'**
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
  /// **'Not verified yet. When MachiNow launches we check each restaurant once, and verified ones get a blue badge customers trust.'**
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

  /// No description provided for @verifiedTooltip.
  ///
  /// In en, this message translates to:
  /// **'Verified by MachiNow'**
  String get verifiedTooltip;

  /// No description provided for @verified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verified;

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
