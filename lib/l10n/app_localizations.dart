import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Waselni'**
  String get appTitle;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @loginRequired.
  ///
  /// In en, this message translates to:
  /// **'Please log in to perform this action.'**
  String get loginRequired;

  /// No description provided for @signup.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get signup;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose language'**
  String get chooseLanguage;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @french.
  ///
  /// In en, this message translates to:
  /// **'French'**
  String get french;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get arabic;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @signingOut.
  ///
  /// In en, this message translates to:
  /// **'Signing out...'**
  String get signingOut;

  /// No description provided for @signOutError.
  ///
  /// In en, this message translates to:
  /// **'Unable to sign out. Please try again.'**
  String get signOutError;

  /// No description provided for @schedules.
  ///
  /// In en, this message translates to:
  /// **'Schedules'**
  String get schedules;

  /// No description provided for @transportSchedules.
  ///
  /// In en, this message translates to:
  /// **'Transport schedules'**
  String get transportSchedules;

  /// No description provided for @scheduleDescription.
  ///
  /// In en, this message translates to:
  /// **'Bus, Metro, Train and TGM schedules will appear here.'**
  String get scheduleDescription;

  /// No description provided for @favorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favorites;

  /// No description provided for @yourFavorites.
  ///
  /// In en, this message translates to:
  /// **'Your favorites'**
  String get yourFavorites;

  /// No description provided for @favoritesDescription.
  ///
  /// In en, this message translates to:
  /// **'Your saved routes and transport lines will appear here.'**
  String get favoritesDescription;

  /// No description provided for @accountInformation.
  ///
  /// In en, this message translates to:
  /// **'Account information'**
  String get accountInformation;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}!'**
  String welcome(String name);

  /// No description provided for @traveler.
  ///
  /// In en, this message translates to:
  /// **'traveler'**
  String get traveler;

  /// No description provided for @journeyStarts.
  ///
  /// In en, this message translates to:
  /// **'Your journey starts here.'**
  String get journeyStarts;

  /// No description provided for @travelSmarter.
  ///
  /// In en, this message translates to:
  /// **'Travel smarter'**
  String get travelSmarter;

  /// No description provided for @travelDescription.
  ///
  /// In en, this message translates to:
  /// **'Find transport information and help other travelers.'**
  String get travelDescription;

  /// No description provided for @transport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get transport;

  /// No description provided for @bus.
  ///
  /// In en, this message translates to:
  /// **'Bus'**
  String get bus;

  /// No description provided for @metro.
  ///
  /// In en, this message translates to:
  /// **'Metro'**
  String get metro;

  /// No description provided for @train.
  ///
  /// In en, this message translates to:
  /// **'Train'**
  String get train;

  /// No description provided for @tgm.
  ///
  /// In en, this message translates to:
  /// **'TGM'**
  String get tgm;

  /// No description provided for @community.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get community;

  /// No description provided for @reportProblem.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get reportProblem;

  /// No description provided for @reportDescription.
  ///
  /// In en, this message translates to:
  /// **'Share delays, crowding or interruptions'**
  String get reportDescription;

  /// No description provided for @transportUpdates.
  ///
  /// In en, this message translates to:
  /// **'Transport updates'**
  String get transportUpdates;

  /// No description provided for @updatesDescription.
  ///
  /// In en, this message translates to:
  /// **'Stay informed about your journeys'**
  String get updatesDescription;

  /// No description provided for @sectionUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This section is not connected to transport data yet.'**
  String get sectionUnavailable;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'{feature} will be available in a future update.'**
  String comingSoon(String feature);

  /// No description provided for @busSchedules.
  ///
  /// In en, this message translates to:
  /// **'Bus schedules'**
  String get busSchedules;

  /// No description provided for @metroSchedules.
  ///
  /// In en, this message translates to:
  /// **'Metro schedules'**
  String get metroSchedules;

  /// No description provided for @trainSchedules.
  ///
  /// In en, this message translates to:
  /// **'Train schedules'**
  String get trainSchedules;

  /// No description provided for @tgmSchedules.
  ///
  /// In en, this message translates to:
  /// **'TGM schedules'**
  String get tgmSchedules;

  /// No description provided for @communityReports.
  ///
  /// In en, this message translates to:
  /// **'Community reports'**
  String get communityReports;

  /// No description provided for @noSchedulesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No schedules available yet.'**
  String get noSchedulesAvailable;

  /// No description provided for @scheduleLoadError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load schedules. Please try again.'**
  String get scheduleLoadError;

  /// No description provided for @reportLoadError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load incidents. Please try again.'**
  String get reportLoadError;

  /// No description provided for @departureTime.
  ///
  /// In en, this message translates to:
  /// **'Departure time'**
  String get departureTime;

  /// No description provided for @operatingDays.
  ///
  /// In en, this message translates to:
  /// **'Operating days'**
  String get operatingDays;

  /// No description provided for @monday.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get monday;

  /// No description provided for @tuesday.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get tuesday;

  /// No description provided for @wednesday.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get wednesday;

  /// No description provided for @thursday.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get thursday;

  /// No description provided for @friday.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get friday;

  /// No description provided for @saturday.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get saturday;

  /// No description provided for @sunday.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get sunday;

  /// No description provided for @officialSchedule.
  ///
  /// In en, this message translates to:
  /// **'Official schedule'**
  String get officialSchedule;

  /// No description provided for @submitSchedule.
  ///
  /// In en, this message translates to:
  /// **'Suggest a schedule'**
  String get submitSchedule;

  /// No description provided for @selectLine.
  ///
  /// In en, this message translates to:
  /// **'Select a transport line'**
  String get selectLine;

  /// No description provided for @noActiveLines.
  ///
  /// In en, this message translates to:
  /// **'No active transport lines available.'**
  String get noActiveLines;

  /// No description provided for @selectDepartureTime.
  ///
  /// In en, this message translates to:
  /// **'Choose departure time'**
  String get selectDepartureTime;

  /// No description provided for @selectAtLeastOneDay.
  ///
  /// In en, this message translates to:
  /// **'Select at least one operating day.'**
  String get selectAtLeastOneDay;

  /// No description provided for @scheduleSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Your schedule suggestion was submitted successfully.'**
  String get scheduleSubmitted;

  /// No description provided for @scheduleSubmitError.
  ///
  /// In en, this message translates to:
  /// **'Unable to submit your suggestion. Please try again.'**
  String get scheduleSubmitError;

  /// No description provided for @transportLines.
  ///
  /// In en, this message translates to:
  /// **'Transport lines'**
  String get transportLines;

  /// No description provided for @noLinesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No transport lines available.'**
  String get noLinesAvailable;

  /// No description provided for @linesLoadError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load transport lines. Please try again.'**
  String get linesLoadError;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @stationsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No stations} =1{1 station} other{{count} stations}}'**
  String stationsCount(int count);

  /// No description provided for @transportStations.
  ///
  /// In en, this message translates to:
  /// **'Transport stations'**
  String get transportStations;

  /// No description provided for @noStationsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No stations available.'**
  String get noStationsAvailable;

  /// No description provided for @stationsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load stations. Please try again.'**
  String get stationsLoadError;

  /// No description provided for @coordinates.
  ///
  /// In en, this message translates to:
  /// **'Coordinates'**
  String get coordinates;

  /// No description provided for @lineDetails.
  ///
  /// In en, this message translates to:
  /// **'Line details'**
  String get lineDetails;

  /// No description provided for @stationDetails.
  ///
  /// In en, this message translates to:
  /// **'Station details'**
  String get stationDetails;

  /// No description provided for @stationsOnLine.
  ///
  /// In en, this message translates to:
  /// **'Served stations'**
  String get stationsOnLine;

  /// No description provided for @noStationsOnLine.
  ///
  /// In en, this message translates to:
  /// **'No stations associated with this line.'**
  String get noStationsOnLine;

  /// No description provided for @linesServingStation.
  ///
  /// In en, this message translates to:
  /// **'Lines serving this station'**
  String get linesServingStation;

  /// No description provided for @noLinesServingStation.
  ///
  /// In en, this message translates to:
  /// **'No lines serve this station.'**
  String get noLinesServingStation;

  /// No description provided for @activeStatus.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get activeStatus;

  /// No description provided for @inactiveStatus.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get inactiveStatus;

  /// No description provided for @noFavorites.
  ///
  /// In en, this message translates to:
  /// **'No favorites yet.'**
  String get noFavorites;

  /// No description provided for @favoriteLines.
  ///
  /// In en, this message translates to:
  /// **'Favorite lines'**
  String get favoriteLines;

  /// No description provided for @favoriteStations.
  ///
  /// In en, this message translates to:
  /// **'Favorite stations'**
  String get favoriteStations;

  /// No description provided for @addedToFavorites.
  ///
  /// In en, this message translates to:
  /// **'Added to favorites'**
  String get addedToFavorites;

  /// No description provided for @removedFromFavorites.
  ///
  /// In en, this message translates to:
  /// **'Removed from favorites'**
  String get removedFromFavorites;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @editName.
  ///
  /// In en, this message translates to:
  /// **'Edit name'**
  String get editName;

  /// No description provided for @chooseAvatar.
  ///
  /// In en, this message translates to:
  /// **'Choose avatar'**
  String get chooseAvatar;

  /// No description provided for @nameUpdated.
  ///
  /// In en, this message translates to:
  /// **'Name updated successfully'**
  String get nameUpdated;

  /// No description provided for @role.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get role;

  /// No description provided for @passenger.
  ///
  /// In en, this message translates to:
  /// **'Passenger'**
  String get passenger;

  /// No description provided for @admin.
  ///
  /// In en, this message translates to:
  /// **'Administrator'**
  String get admin;

  /// No description provided for @reputationPoints.
  ///
  /// In en, this message translates to:
  /// **'Reputation points'**
  String get reputationPoints;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @confirmSignOut.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to sign out?'**
  String get confirmSignOut;

  /// No description provided for @reportProblemTitle.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get reportProblemTitle;

  /// No description provided for @transportType.
  ///
  /// In en, this message translates to:
  /// **'Transport type'**
  String get transportType;

  /// No description provided for @affectedLine.
  ///
  /// In en, this message translates to:
  /// **'Affected line'**
  String get affectedLine;

  /// No description provided for @selectLineHint.
  ///
  /// In en, this message translates to:
  /// **'Select the line'**
  String get selectLineHint;

  /// No description provided for @noActiveLinesForType.
  ///
  /// In en, this message translates to:
  /// **'No active lines for this transport type.'**
  String get noActiveLinesForType;

  /// No description provided for @lineLabel.
  ///
  /// In en, this message translates to:
  /// **'Line {name} ({code})'**
  String lineLabel(String name, String code);

  /// No description provided for @incidentType.
  ///
  /// In en, this message translates to:
  /// **'Incident type'**
  String get incidentType;

  /// No description provided for @descriptionOptional.
  ///
  /// In en, this message translates to:
  /// **'Details (optional)'**
  String get descriptionOptional;

  /// No description provided for @descriptionHint.
  ///
  /// In en, this message translates to:
  /// **'E.g.: More than 20 min wait at République station...'**
  String get descriptionHint;

  /// No description provided for @publishReport.
  ///
  /// In en, this message translates to:
  /// **'Publish report'**
  String get publishReport;

  /// No description provided for @submitting.
  ///
  /// In en, this message translates to:
  /// **'Submitting...'**
  String get submitting;

  /// No description provided for @reportShared.
  ///
  /// In en, this message translates to:
  /// **'Report shared with the community!'**
  String get reportShared;

  /// No description provided for @reportError.
  ///
  /// In en, this message translates to:
  /// **'Submission error: {error}'**
  String reportError(String error);

  /// No description provided for @pleaseSelectLine.
  ///
  /// In en, this message translates to:
  /// **'Please select a line'**
  String get pleaseSelectLine;

  /// No description provided for @pleaseChooseLine.
  ///
  /// In en, this message translates to:
  /// **'Please choose a line'**
  String get pleaseChooseLine;

  /// No description provided for @anonymousTraveler.
  ///
  /// In en, this message translates to:
  /// **'Anonymous traveler'**
  String get anonymousTraveler;

  /// No description provided for @defaultAuthorName.
  ///
  /// In en, this message translates to:
  /// **'Waselni traveler'**
  String get defaultAuthorName;

  /// No description provided for @linesLoadingError.
  ///
  /// In en, this message translates to:
  /// **'Error loading lines: {error}'**
  String linesLoadingError(String error);

  /// No description provided for @reportTypeDelay.
  ///
  /// In en, this message translates to:
  /// **'Delay / Wait'**
  String get reportTypeDelay;

  /// No description provided for @reportTypeCrowded.
  ///
  /// In en, this message translates to:
  /// **'High crowding'**
  String get reportTypeCrowded;

  /// No description provided for @reportTypeBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Breakdown / Incident'**
  String get reportTypeBreakdown;

  /// No description provided for @reportTypeInterruption.
  ///
  /// In en, this message translates to:
  /// **'Interruption'**
  String get reportTypeInterruption;

  /// No description provided for @reportTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get reportTypeOther;

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get justNow;

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} min ago'**
  String minutesAgo(int count);

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} h ago'**
  String hoursAgo(int count);

  /// No description provided for @liveMapTab.
  ///
  /// In en, this message translates to:
  /// **'Live Map'**
  String get liveMapTab;

  /// No description provided for @stationsTab.
  ///
  /// In en, this message translates to:
  /// **'Stations'**
  String get stationsTab;

  /// No description provided for @schedulesTab.
  ///
  /// In en, this message translates to:
  /// **'Schedules'**
  String get schedulesTab;

  /// No description provided for @noVehiclesOnLine.
  ///
  /// In en, this message translates to:
  /// **'No vehicles currently operating on this line.'**
  String get noVehiclesOnLine;

  /// No description provided for @etaArrivingIn.
  ///
  /// In en, this message translates to:
  /// **'Arriving in ~{minutes} min'**
  String etaArrivingIn(int minutes);

  /// No description provided for @etaAtStop.
  ///
  /// In en, this message translates to:
  /// **'At station'**
  String get etaAtStop;

  /// No description provided for @nextStop.
  ///
  /// In en, this message translates to:
  /// **'Next stop'**
  String get nextStop;

  /// No description provided for @estimatedArrival.
  ///
  /// In en, this message translates to:
  /// **'Estimated arrival at {time}'**
  String estimatedArrival(String time);

  /// No description provided for @remainingWaitTime.
  ///
  /// In en, this message translates to:
  /// **'Remaining wait time'**
  String get remainingWaitTime;

  /// No description provided for @stopPassed.
  ///
  /// In en, this message translates to:
  /// **'Already departed'**
  String get stopPassed;

  /// No description provided for @incomingVehicleEta.
  ///
  /// In en, this message translates to:
  /// **'In ~{minutes} min ({time})'**
  String incomingVehicleEta(int minutes, String time);

  /// No description provided for @searchLinesHint.
  ///
  /// In en, this message translates to:
  /// **'Search lines (name, code)...'**
  String get searchLinesHint;

  /// No description provided for @searchStationsHint.
  ///
  /// In en, this message translates to:
  /// **'Search stations...'**
  String get searchStationsHint;

  /// No description provided for @noSearchResults.
  ///
  /// In en, this message translates to:
  /// **'No results found for \"{query}\"'**
  String noSearchResults(String query);

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @tripPlanner.
  ///
  /// In en, this message translates to:
  /// **'Trip Planner'**
  String get tripPlanner;

  /// No description provided for @tripPlannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Route & Trip Planner'**
  String get tripPlannerTitle;

  /// No description provided for @departureStation.
  ///
  /// In en, this message translates to:
  /// **'Departure station'**
  String get departureStation;

  /// No description provided for @arrivalStation.
  ///
  /// In en, this message translates to:
  /// **'Arrival station'**
  String get arrivalStation;

  /// No description provided for @selectDeparture.
  ///
  /// In en, this message translates to:
  /// **'Select departure'**
  String get selectDeparture;

  /// No description provided for @selectArrival.
  ///
  /// In en, this message translates to:
  /// **'Select destination'**
  String get selectArrival;

  /// No description provided for @swapStations.
  ///
  /// In en, this message translates to:
  /// **'Swap departure and arrival'**
  String get swapStations;

  /// No description provided for @findRoute.
  ///
  /// In en, this message translates to:
  /// **'Find route'**
  String get findRoute;

  /// No description provided for @directRoute.
  ///
  /// In en, this message translates to:
  /// **'Direct'**
  String get directRoute;

  /// No description provided for @transferCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Direct} =1{1 transfer} other{{count} transfers}}'**
  String transferCount(int count);

  /// No description provided for @transferAt.
  ///
  /// In en, this message translates to:
  /// **'Transfer at {station}'**
  String transferAt(String station);

  /// No description provided for @boardLine.
  ///
  /// In en, this message translates to:
  /// **'Take {type} {code} towards {destination}'**
  String boardLine(String type, String code, String destination);

  /// No description provided for @getOffAt.
  ///
  /// In en, this message translates to:
  /// **'Get off at {station}'**
  String getOffAt(String station);

  /// No description provided for @stopsDuration.
  ///
  /// In en, this message translates to:
  /// **'{stops, plural, =1{1 stop (~{minutes} min)} other{{stops} stops (~{minutes} min)}}'**
  String stopsDuration(int stops, int minutes);

  /// No description provided for @noRouteFound.
  ///
  /// In en, this message translates to:
  /// **'No route found between these two stations.'**
  String get noRouteFound;

  /// No description provided for @sameStationSelected.
  ///
  /// In en, this message translates to:
  /// **'Departure and arrival stations are identical.'**
  String get sameStationSelected;

  /// No description provided for @selectBothStations.
  ///
  /// In en, this message translates to:
  /// **'Please choose both departure and destination stations.'**
  String get selectBothStations;

  /// No description provided for @adminDashboard.
  ///
  /// In en, this message translates to:
  /// **'Admin Dashboard'**
  String get adminDashboard;

  /// No description provided for @adminDashboardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Moderate schedules and incident reports'**
  String get adminDashboardSubtitle;

  /// No description provided for @pendingSchedules.
  ///
  /// In en, this message translates to:
  /// **'Pending Schedules'**
  String get pendingSchedules;

  /// No description provided for @noPendingSchedules.
  ///
  /// In en, this message translates to:
  /// **'No schedules pending moderation'**
  String get noPendingSchedules;

  /// No description provided for @approve.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approve;

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @scheduleApproved.
  ///
  /// In en, this message translates to:
  /// **'Schedule approved successfully'**
  String get scheduleApproved;

  /// No description provided for @scheduleRejected.
  ///
  /// In en, this message translates to:
  /// **'Schedule rejected'**
  String get scheduleRejected;

  /// No description provided for @reportsModeration.
  ///
  /// In en, this message translates to:
  /// **'Incident Reports'**
  String get reportsModeration;

  /// No description provided for @noReportsToModerate.
  ///
  /// In en, this message translates to:
  /// **'No active incident reports'**
  String get noReportsToModerate;

  /// No description provided for @dismissReport.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismissReport;

  /// No description provided for @reportDismissed.
  ///
  /// In en, this message translates to:
  /// **'Report dismissed'**
  String get reportDismissed;

  /// No description provided for @accessDenied.
  ///
  /// In en, this message translates to:
  /// **'Access restricted to administrators.'**
  String get accessDenied;

  /// No description provided for @submittedBy.
  ///
  /// In en, this message translates to:
  /// **'Submitted by {name}'**
  String submittedBy(String name);

  /// No description provided for @waselniAdmin.
  ///
  /// In en, this message translates to:
  /// **'WASELNI ADMIN'**
  String get waselniAdmin;

  /// No description provided for @welcomeAdministrator.
  ///
  /// In en, this message translates to:
  /// **'Welcome, Administrator'**
  String get welcomeAdministrator;

  /// No description provided for @awaitingReview.
  ///
  /// In en, this message translates to:
  /// **'Awaiting review'**
  String get awaitingReview;

  /// No description provided for @requireAttention.
  ///
  /// In en, this message translates to:
  /// **'Require attention'**
  String get requireAttention;

  /// No description provided for @moderationCenter.
  ///
  /// In en, this message translates to:
  /// **'Moderation Center'**
  String get moderationCenter;

  /// No description provided for @scheduleModeration.
  ///
  /// In en, this message translates to:
  /// **'Schedule Moderation'**
  String get scheduleModeration;

  /// No description provided for @scheduleModerationDesc.
  ///
  /// In en, this message translates to:
  /// **'Review community-submitted schedules'**
  String get scheduleModerationDesc;

  /// No description provided for @incidentModeration.
  ///
  /// In en, this message translates to:
  /// **'Incident Moderation'**
  String get incidentModeration;

  /// No description provided for @incidentModerationDesc.
  ///
  /// In en, this message translates to:
  /// **'Review delays, breakdowns, overcrowding'**
  String get incidentModerationDesc;

  /// No description provided for @userManagement.
  ///
  /// In en, this message translates to:
  /// **'User Management'**
  String get userManagement;

  /// No description provided for @userManagementDesc.
  ///
  /// In en, this message translates to:
  /// **'View users and manage account status'**
  String get userManagementDesc;

  /// No description provided for @rejectionReason.
  ///
  /// In en, this message translates to:
  /// **'Rejection reason'**
  String get rejectionReason;

  /// No description provided for @rejectionReasonHint.
  ///
  /// In en, this message translates to:
  /// **'E.g. Inaccurate schedule, duplicate...'**
  String get rejectionReasonHint;

  /// No description provided for @rejectScheduleDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Reject Schedule Proposal'**
  String get rejectScheduleDialogTitle;

  /// No description provided for @confirmReject.
  ///
  /// In en, this message translates to:
  /// **'Confirm Rejection'**
  String get confirmReject;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @inactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get inactive;

  /// No description provided for @searchUsersHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name or email...'**
  String get searchUsersHint;

  /// No description provided for @reputation.
  ///
  /// In en, this message translates to:
  /// **'Reputation'**
  String get reputation;

  /// No description provided for @deactivateAccount.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get deactivateAccount;

  /// No description provided for @activateAccount.
  ///
  /// In en, this message translates to:
  /// **'Activate'**
  String get activateAccount;

  /// No description provided for @userStatusUpdated.
  ///
  /// In en, this message translates to:
  /// **'User status updated'**
  String get userStatusUpdated;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @filterStatus.
  ///
  /// In en, this message translates to:
  /// **'Filter by status'**
  String get filterStatus;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @approved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get approved;

  /// No description provided for @rejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get rejected;

  /// No description provided for @switchToPassenger.
  ///
  /// In en, this message translates to:
  /// **'Passenger Mode'**
  String get switchToPassenger;

  /// No description provided for @itemsPendingCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{0 pending} =1{1 pending} other{{count} pending}}'**
  String itemsPendingCount(int count);

  /// No description provided for @usersCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{0 users} =1{1 user} other{{count} users}}'**
  String usersCount(int count);

  /// No description provided for @liveIncidentsTab.
  ///
  /// In en, this message translates to:
  /// **'Incidents'**
  String get liveIncidentsTab;

  /// No description provided for @noIncidentsOnLine.
  ///
  /// In en, this message translates to:
  /// **'No incidents reported on this line.'**
  String get noIncidentsOnLine;

  /// No description provided for @trafficFluid.
  ///
  /// In en, this message translates to:
  /// **'Normal and smooth traffic'**
  String get trafficFluid;

  /// No description provided for @reportIncidentForLine.
  ///
  /// In en, this message translates to:
  /// **'Report an incident on this line'**
  String get reportIncidentForLine;

  /// No description provided for @lineIncidentsActive.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 active incident on this line} other{{count} active incidents on this line}}'**
  String lineIncidentsActive(int count);

  /// No description provided for @adminNotificationCenter.
  ///
  /// In en, this message translates to:
  /// **'Notification Center'**
  String get adminNotificationCenter;

  /// No description provided for @adminNotificationCenterDesc.
  ///
  /// In en, this message translates to:
  /// **'Broadcast general or targeted announcements to travelers'**
  String get adminNotificationCenterDesc;

  /// No description provided for @notificationsBroadcastsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{0 announcements} =1{1 announcement} other{{count} announcements}}'**
  String notificationsBroadcastsCount(int count);

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @newBroadcast.
  ///
  /// In en, this message translates to:
  /// **'New announcement'**
  String get newBroadcast;

  /// No description provided for @broadcastAudience.
  ///
  /// In en, this message translates to:
  /// **'Target audience'**
  String get broadcastAudience;

  /// No description provided for @audienceAll.
  ///
  /// In en, this message translates to:
  /// **'All travelers'**
  String get audienceAll;

  /// No description provided for @audienceLine.
  ///
  /// In en, this message translates to:
  /// **'By specific line'**
  String get audienceLine;

  /// No description provided for @broadcastTitle.
  ///
  /// In en, this message translates to:
  /// **'Announcement title'**
  String get broadcastTitle;

  /// No description provided for @broadcastTitleHint.
  ///
  /// In en, this message translates to:
  /// **'E.g.: Network maintenance, weather alert...'**
  String get broadcastTitleHint;

  /// No description provided for @broadcastBody.
  ///
  /// In en, this message translates to:
  /// **'Announcement message'**
  String get broadcastBody;

  /// No description provided for @broadcastBodyHint.
  ///
  /// In en, this message translates to:
  /// **'Details for travelers...'**
  String get broadcastBodyHint;

  /// No description provided for @previewNotification.
  ///
  /// In en, this message translates to:
  /// **'Notification preview'**
  String get previewNotification;

  /// No description provided for @sendBroadcast.
  ///
  /// In en, this message translates to:
  /// **'Broadcast announcement'**
  String get sendBroadcast;

  /// No description provided for @confirmBroadcastTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm broadcast'**
  String get confirmBroadcastTitle;

  /// No description provided for @confirmBroadcastMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to broadcast this push notification?'**
  String get confirmBroadcastMessage;

  /// No description provided for @broadcastSentSuccess.
  ///
  /// In en, this message translates to:
  /// **'Announcement broadcast successfully'**
  String get broadcastSentSuccess;

  /// No description provided for @noBroadcasts.
  ///
  /// In en, this message translates to:
  /// **'No administrative announcements sent'**
  String get noBroadcasts;

  /// No description provided for @deliveredCount.
  ///
  /// In en, this message translates to:
  /// **'{count} delivered'**
  String deliveredCount(int count);

  /// No description provided for @failedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} failed'**
  String failedCount(int count);

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get requiredField;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;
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
      <String>['ar', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
