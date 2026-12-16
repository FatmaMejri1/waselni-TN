// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Waselni';

  @override
  String get login => 'Login';

  @override
  String get loginRequired => 'Please log in to perform this action.';

  @override
  String get signup => 'Sign up';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get logout => 'Log out';

  @override
  String get home => 'Home';

  @override
  String get chooseLanguage => 'Choose language';

  @override
  String get english => 'English';

  @override
  String get french => 'French';

  @override
  String get arabic => 'Arabic';

  @override
  String get notifications => 'Notifications';

  @override
  String get account => 'Account';

  @override
  String get signingOut => 'Signing out...';

  @override
  String get signOutError => 'Unable to sign out. Please try again.';

  @override
  String get schedules => 'Schedules';

  @override
  String get transportSchedules => 'Transport schedules';

  @override
  String get scheduleDescription =>
      'Bus, Metro, Train and TGM schedules will appear here.';

  @override
  String get favorites => 'Favorites';

  @override
  String get yourFavorites => 'Your favorites';

  @override
  String get favoritesDescription =>
      'Your saved routes and transport lines will appear here.';

  @override
  String get accountInformation => 'Account information';

  @override
  String welcome(String name) {
    return 'Welcome, $name!';
  }

  @override
  String get traveler => 'traveler';

  @override
  String get journeyStarts => 'Your journey starts here.';

  @override
  String get travelSmarter => 'Travel smarter';

  @override
  String get travelDescription =>
      'Find transport information and help other travelers.';

  @override
  String get transport => 'Transport';

  @override
  String get bus => 'Bus';

  @override
  String get metro => 'Metro';

  @override
  String get train => 'Train';

  @override
  String get tgm => 'TGM';

  @override
  String get community => 'Community';

  @override
  String get reportProblem => 'Report a problem';

  @override
  String get reportDescription => 'Share delays, crowding or interruptions';

  @override
  String get transportUpdates => 'Transport updates';

  @override
  String get updatesDescription => 'Stay informed about your journeys';

  @override
  String get sectionUnavailable =>
      'This section is not connected to transport data yet.';

  @override
  String comingSoon(String feature) {
    return '$feature will be available in a future update.';
  }

  @override
  String get busSchedules => 'Bus schedules';

  @override
  String get metroSchedules => 'Metro schedules';

  @override
  String get trainSchedules => 'Train schedules';

  @override
  String get tgmSchedules => 'TGM schedules';

  @override
  String get communityReports => 'Community reports';

  @override
  String get noSchedulesAvailable => 'No schedules available yet.';

  @override
  String get scheduleLoadError => 'Unable to load schedules. Please try again.';

  @override
  String get reportLoadError => 'Unable to load incidents. Please try again.';

  @override
  String get departureTime => 'Departure time';

  @override
  String get operatingDays => 'Operating days';

  @override
  String get monday => 'Monday';

  @override
  String get tuesday => 'Tuesday';

  @override
  String get wednesday => 'Wednesday';

  @override
  String get thursday => 'Thursday';

  @override
  String get friday => 'Friday';

  @override
  String get saturday => 'Saturday';

  @override
  String get sunday => 'Sunday';

  @override
  String get officialSchedule => 'Official schedule';

  @override
  String get submitSchedule => 'Suggest a schedule';

  @override
  String get selectLine => 'Select a transport line';

  @override
  String get noActiveLines => 'No active transport lines available.';

  @override
  String get selectDepartureTime => 'Choose departure time';

  @override
  String get selectAtLeastOneDay => 'Select at least one operating day.';

  @override
  String get scheduleSubmitted =>
      'Your schedule suggestion was submitted successfully.';

  @override
  String get scheduleSubmitError =>
      'Unable to submit your suggestion. Please try again.';

  @override
  String get transportLines => 'Transport lines';

  @override
  String get noLinesAvailable => 'No transport lines available.';

  @override
  String get linesLoadError =>
      'Unable to load transport lines. Please try again.';

  @override
  String get retry => 'Retry';

  @override
  String stationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stations',
      one: '1 station',
      zero: 'No stations',
    );
    return '$_temp0';
  }

  @override
  String get transportStations => 'Transport stations';

  @override
  String get noStationsAvailable => 'No stations available.';

  @override
  String get stationsLoadError => 'Unable to load stations. Please try again.';

  @override
  String get coordinates => 'Coordinates';

  @override
  String get lineDetails => 'Line details';

  @override
  String get stationDetails => 'Station details';

  @override
  String get stationsOnLine => 'Served stations';

  @override
  String get noStationsOnLine => 'No stations associated with this line.';

  @override
  String get linesServingStation => 'Lines serving this station';

  @override
  String get noLinesServingStation => 'No lines serve this station.';

  @override
  String get activeStatus => 'Active';

  @override
  String get inactiveStatus => 'Inactive';

  @override
  String get noFavorites => 'No favorites yet.';

  @override
  String get favoriteLines => 'Favorite lines';

  @override
  String get favoriteStations => 'Favorite stations';

  @override
  String get addedToFavorites => 'Added to favorites';

  @override
  String get removedFromFavorites => 'Removed from favorites';

  @override
  String get profile => 'Profile';

  @override
  String get editName => 'Edit name';

  @override
  String get chooseAvatar => 'Choose avatar';

  @override
  String get nameUpdated => 'Name updated successfully';

  @override
  String get role => 'Role';

  @override
  String get passenger => 'Passenger';

  @override
  String get admin => 'Administrator';

  @override
  String get reputationPoints => 'Reputation points';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get theme => 'Theme';

  @override
  String get confirmSignOut => 'Are you sure you want to sign out?';

  @override
  String get reportProblemTitle => 'Report a problem';

  @override
  String get transportType => 'Transport type';

  @override
  String get affectedLine => 'Affected line';

  @override
  String get selectLineHint => 'Select the line';

  @override
  String get noActiveLinesForType => 'No active lines for this transport type.';

  @override
  String lineLabel(String name, String code) {
    return 'Line $name ($code)';
  }

  @override
  String get incidentType => 'Incident type';

  @override
  String get descriptionOptional => 'Details (optional)';

  @override
  String get descriptionHint =>
      'E.g.: More than 20 min wait at République station...';

  @override
  String get publishReport => 'Publish report';

  @override
  String get submitting => 'Submitting...';

  @override
  String get reportShared => 'Report shared with the community!';

  @override
  String reportError(String error) {
    return 'Submission error: $error';
  }

  @override
  String get pleaseSelectLine => 'Please select a line';

  @override
  String get pleaseChooseLine => 'Please choose a line';

  @override
  String get anonymousTraveler => 'Anonymous traveler';

  @override
  String get defaultAuthorName => 'Waselni traveler';

  @override
  String linesLoadingError(String error) {
    return 'Error loading lines: $error';
  }

  @override
  String get reportTypeDelay => 'Delay / Wait';

  @override
  String get reportTypeCrowded => 'High crowding';

  @override
  String get reportTypeBreakdown => 'Breakdown / Incident';

  @override
  String get reportTypeInterruption => 'Interruption';

  @override
  String get reportTypeOther => 'Other';

  @override
  String get justNow => 'Just now';

  @override
  String minutesAgo(int count) {
    return '$count min ago';
  }

  @override
  String hoursAgo(int count) {
    return '$count h ago';
  }

  @override
  String get liveMapTab => 'Live Map';

  @override
  String get stationsTab => 'Stations';

  @override
  String get schedulesTab => 'Schedules';

  @override
  String get noVehiclesOnLine =>
      'No vehicles currently operating on this line.';

  @override
  String etaArrivingIn(int minutes) {
    return 'Arriving in ~$minutes min';
  }

  @override
  String get etaAtStop => 'At station';

  @override
  String get nextStop => 'Next stop';

  @override
  String estimatedArrival(String time) {
    return 'Estimated arrival at $time';
  }

  @override
  String get remainingWaitTime => 'Remaining wait time';

  @override
  String get stopPassed => 'Already departed';

  @override
  String incomingVehicleEta(int minutes, String time) {
    return 'In ~$minutes min ($time)';
  }

  @override
  String get searchLinesHint => 'Search lines (name, code)...';

  @override
  String get searchStationsHint => 'Search stations...';

  @override
  String noSearchResults(String query) {
    return 'No results found for \"$query\"';
  }

  @override
  String get clearSearch => 'Clear search';

  @override
  String get tripPlanner => 'Trip Planner';

  @override
  String get tripPlannerTitle => 'Route & Trip Planner';

  @override
  String get departureStation => 'Departure station';

  @override
  String get arrivalStation => 'Arrival station';

  @override
  String get selectDeparture => 'Select departure';

  @override
  String get selectArrival => 'Select destination';

  @override
  String get swapStations => 'Swap departure and arrival';

  @override
  String get findRoute => 'Find route';

  @override
  String get directRoute => 'Direct';

  @override
  String transferCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transfers',
      one: '1 transfer',
      zero: 'Direct',
    );
    return '$_temp0';
  }

  @override
  String transferAt(String station) {
    return 'Transfer at $station';
  }

  @override
  String boardLine(String type, String code, String destination) {
    return 'Take $type $code towards $destination';
  }

  @override
  String getOffAt(String station) {
    return 'Get off at $station';
  }

  @override
  String stopsDuration(int stops, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      stops,
      locale: localeName,
      other: '$stops stops (~$minutes min)',
      one: '1 stop (~$minutes min)',
    );
    return '$_temp0';
  }

  @override
  String get noRouteFound => 'No route found between these two stations.';

  @override
  String get sameStationSelected =>
      'Departure and arrival stations are identical.';

  @override
  String get selectBothStations =>
      'Please choose both departure and destination stations.';

  @override
  String get adminDashboard => 'Admin Dashboard';

  @override
  String get adminDashboardSubtitle =>
      'Moderate schedules and incident reports';

  @override
  String get pendingSchedules => 'Pending Schedules';

  @override
  String get noPendingSchedules => 'No schedules pending moderation';

  @override
  String get approve => 'Approve';

  @override
  String get reject => 'Reject';

  @override
  String get scheduleApproved => 'Schedule approved successfully';

  @override
  String get scheduleRejected => 'Schedule rejected';

  @override
  String get reportsModeration => 'Incident Reports';

  @override
  String get noReportsToModerate => 'No active incident reports';

  @override
  String get dismissReport => 'Dismiss';

  @override
  String get reportDismissed => 'Report dismissed';

  @override
  String get accessDenied => 'Access restricted to administrators.';

  @override
  String submittedBy(String name) {
    return 'Submitted by $name';
  }

  @override
  String get waselniAdmin => 'WASELNI ADMIN';

  @override
  String get welcomeAdministrator => 'Welcome, Administrator';

  @override
  String get awaitingReview => 'Awaiting review';

  @override
  String get requireAttention => 'Require attention';

  @override
  String get moderationCenter => 'Moderation Center';

  @override
  String get scheduleModeration => 'Schedule Moderation';

  @override
  String get scheduleModerationDesc => 'Review community-submitted schedules';

  @override
  String get incidentModeration => 'Incident Moderation';

  @override
  String get incidentModerationDesc =>
      'Review delays, breakdowns, overcrowding';

  @override
  String get userManagement => 'User Management';

  @override
  String get userManagementDesc => 'View users and manage account status';

  @override
  String get rejectionReason => 'Rejection reason';

  @override
  String get rejectionReasonHint => 'E.g. Inaccurate schedule, duplicate...';

  @override
  String get rejectScheduleDialogTitle => 'Reject Schedule Proposal';

  @override
  String get confirmReject => 'Confirm Rejection';

  @override
  String get active => 'Active';

  @override
  String get inactive => 'Inactive';

  @override
  String get searchUsersHint => 'Search by name or email...';

  @override
  String get reputation => 'Reputation';

  @override
  String get deactivateAccount => 'Deactivate';

  @override
  String get activateAccount => 'Activate';

  @override
  String get userStatusUpdated => 'User status updated';

  @override
  String get all => 'All';

  @override
  String get filterStatus => 'Filter by status';

  @override
  String get pending => 'Pending';

  @override
  String get approved => 'Approved';

  @override
  String get rejected => 'Rejected';

  @override
  String get switchToPassenger => 'Passenger Mode';

  @override
  String itemsPendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pending',
      one: '1 pending',
      zero: '0 pending',
    );
    return '$_temp0';
  }

  @override
  String usersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count users',
      one: '1 user',
      zero: '0 users',
    );
    return '$_temp0';
  }

  @override
  String get liveIncidentsTab => 'Incidents';

  @override
  String get noIncidentsOnLine => 'No incidents reported on this line.';

  @override
  String get trafficFluid => 'Normal and smooth traffic';

  @override
  String get reportIncidentForLine => 'Report an incident on this line';

  @override
  String lineIncidentsActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active incidents on this line',
      one: '1 active incident on this line',
    );
    return '$_temp0';
  }

  @override
  String get adminNotificationCenter => 'Notification Center';

  @override
  String get adminNotificationCenterDesc =>
      'Broadcast general or targeted announcements to travelers';

  @override
  String notificationsBroadcastsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count announcements',
      one: '1 announcement',
      zero: '0 announcements',
    );
    return '$_temp0';
  }

  @override
  String get history => 'History';

  @override
  String get newBroadcast => 'New announcement';

  @override
  String get broadcastAudience => 'Target audience';

  @override
  String get audienceAll => 'All travelers';

  @override
  String get audienceLine => 'By specific line';

  @override
  String get broadcastTitle => 'Announcement title';

  @override
  String get broadcastTitleHint =>
      'E.g.: Network maintenance, weather alert...';

  @override
  String get broadcastBody => 'Announcement message';

  @override
  String get broadcastBodyHint => 'Details for travelers...';

  @override
  String get previewNotification => 'Notification preview';

  @override
  String get sendBroadcast => 'Broadcast announcement';

  @override
  String get confirmBroadcastTitle => 'Confirm broadcast';

  @override
  String get confirmBroadcastMessage =>
      'Are you sure you want to broadcast this push notification?';

  @override
  String get broadcastSentSuccess => 'Announcement broadcast successfully';

  @override
  String get noBroadcasts => 'No administrative announcements sent';

  @override
  String deliveredCount(int count) {
    return '$count delivered';
  }

  @override
  String failedCount(int count) {
    return '$count failed';
  }

  @override
  String get requiredField => 'This field is required';

  @override
  String get loading => 'Loading...';
}
