// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'واصلني';

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get loginRequired => 'يرجى تسجيل الدخول للقيام بهذا الإجراء.';

  @override
  String get signup => 'إنشاء حساب';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get forgotPassword => 'هل نسيت كلمة المرور؟';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get home => 'الرئيسية';

  @override
  String get chooseLanguage => 'اختر اللغة';

  @override
  String get english => 'الإنجليزية';

  @override
  String get french => 'الفرنسية';

  @override
  String get arabic => 'العربية';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get account => 'الحساب';

  @override
  String get signingOut => 'جارٍ تسجيل الخروج...';

  @override
  String get signOutError => 'تعذر تسجيل الخروج. يرجى المحاولة مرة أخرى.';

  @override
  String get schedules => 'الجداول';

  @override
  String get transportSchedules => 'مواعيد النقل';

  @override
  String get scheduleDescription =>
      'ستظهر هنا مواعيد الحافلات والمترو والقطارات وTGM.';

  @override
  String get favorites => 'المفضلة';

  @override
  String get yourFavorites => 'العناصر المفضلة لديك';

  @override
  String get favoritesDescription => 'ستظهر هنا مساراتك وخطوط النقل المحفوظة.';

  @override
  String get accountInformation => 'معلومات الحساب';

  @override
  String welcome(String name) {
    return 'مرحبًا، $name!';
  }

  @override
  String get traveler => 'مسافر';

  @override
  String get journeyStarts => 'رحلتك تبدأ من هنا.';

  @override
  String get travelSmarter => 'تنقّل بذكاء';

  @override
  String get travelDescription =>
      'اعثر على معلومات النقل وساعد المسافرين الآخرين.';

  @override
  String get transport => 'وسائل النقل';

  @override
  String get bus => 'الحافلة';

  @override
  String get metro => 'المترو';

  @override
  String get train => 'القطار';

  @override
  String get tgm => 'TGM';

  @override
  String get community => 'المجتمع';

  @override
  String get reportProblem => 'الإبلاغ عن مشكلة';

  @override
  String get reportDescription =>
      'شارك معلومات عن التأخير أو الازدحام أو الانقطاعات.';

  @override
  String get transportUpdates => 'تحديثات النقل';

  @override
  String get updatesDescription => 'ابقَ على اطلاع برحلاتك.';

  @override
  String get sectionUnavailable =>
      'هذا القسم غير مرتبط ببيانات النقل حتى الآن.';

  @override
  String comingSoon(String feature) {
    return 'ستتوفر ميزة $feature في تحديث مستقبلي.';
  }

  @override
  String get busSchedules => 'مواعيد الحافلات';

  @override
  String get metroSchedules => 'مواعيد المترو';

  @override
  String get trainSchedules => 'مواعيد القطارات';

  @override
  String get tgmSchedules => 'مواعيد TGM';

  @override
  String get communityReports => 'بلاغات المجتمع';

  @override
  String get noSchedulesAvailable => 'لا توجد مواعيد متاحة حاليًا.';

  @override
  String get scheduleLoadError =>
      'تعذر تحميل المواعيد. يرجى المحاولة مرة أخرى.';

  @override
  String get reportLoadError => 'تعذر تحميل الحوادث. يرجى المحاولة مرة أخرى.';

  @override
  String get departureTime => 'وقت المغادرة';

  @override
  String get operatingDays => 'أيام العمل';

  @override
  String get monday => 'الاثنين';

  @override
  String get tuesday => 'الثلاثاء';

  @override
  String get wednesday => 'الأربعاء';

  @override
  String get thursday => 'الخميس';

  @override
  String get friday => 'الجمعة';

  @override
  String get saturday => 'السبت';

  @override
  String get sunday => 'الأحد';

  @override
  String get officialSchedule => 'موعد رسمي';

  @override
  String get submitSchedule => 'اقتراح موعد';

  @override
  String get selectLine => 'اختر خط النقل';

  @override
  String get noActiveLines => 'لا توجد خطوط نقل نشطة متاحة.';

  @override
  String get selectDepartureTime => 'اختر وقت المغادرة';

  @override
  String get selectAtLeastOneDay => 'اختر يوم تشغيل واحدًا على الأقل.';

  @override
  String get scheduleSubmitted => 'تم إرسال اقتراح الموعد بنجاح.';

  @override
  String get scheduleSubmitError =>
      'تعذر إرسال اقتراحك. يرجى المحاولة مرة أخرى.';

  @override
  String get transportLines => 'خطوط النقل';

  @override
  String get noLinesAvailable => 'لا توجد خطوط نقل متاحة.';

  @override
  String get linesLoadError => 'تعذر تحميل خطوط النقل. يرجى المحاولة مرة أخرى.';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String stationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count محطة',
      one: 'محطة واحدة',
      zero: 'لا توجد محطات',
    );
    return '$_temp0';
  }

  @override
  String get transportStations => 'محطات النقل';

  @override
  String get noStationsAvailable => 'لا توجد محطات متاحة.';

  @override
  String get stationsLoadError => 'تعذر تحميل المحطات. يرجى المحاولة مرة أخرى.';

  @override
  String get coordinates => 'الإحداثيات';

  @override
  String get lineDetails => 'تفاصيل الخط';

  @override
  String get stationDetails => 'تفاصيل المحطة';

  @override
  String get stationsOnLine => 'المحطات المخدومة';

  @override
  String get noStationsOnLine => 'لا توجد محطات مرتبطة بهذا الخط.';

  @override
  String get linesServingStation => 'الخطوط التي تخدم هذه المحطة';

  @override
  String get noLinesServingStation => 'لا توجد خطوط تخدم هذه المحطة.';

  @override
  String get activeStatus => 'نشط';

  @override
  String get inactiveStatus => 'غير نشط';

  @override
  String get noFavorites => 'لا توجد عناصر مفضلة حتى الآن.';

  @override
  String get favoriteLines => 'الخطوط المفضلة';

  @override
  String get favoriteStations => 'المحطات المفضلة';

  @override
  String get addedToFavorites => 'تمت الإضافة إلى المفضلة';

  @override
  String get removedFromFavorites => 'تمت الإزالة من المفضلة';

  @override
  String get profile => 'الملف الشخصي';

  @override
  String get editName => 'تعديل الاسم';

  @override
  String get chooseAvatar => 'اختر صورة رمزية';

  @override
  String get nameUpdated => 'تم تحديث الاسم بنجاح';

  @override
  String get role => 'الدور';

  @override
  String get passenger => 'مسافر';

  @override
  String get admin => 'مشرف';

  @override
  String get reputationPoints => 'نقاط السمعة';

  @override
  String get cancel => 'إلغاء';

  @override
  String get save => 'حفظ';

  @override
  String get theme => 'المظهر';

  @override
  String get confirmSignOut => 'هل أنت متأكد أنك تريد تسجيل الخروج؟';

  @override
  String get reportProblemTitle => 'الإبلاغ عن مشكلة';

  @override
  String get transportType => 'نوع وسيلة النقل';

  @override
  String get affectedLine => 'الخط المعني';

  @override
  String get selectLineHint => 'اختر الخط';

  @override
  String get noActiveLinesForType => 'لا توجد خطوط نشطة لهذا النوع من النقل.';

  @override
  String lineLabel(String name, String code) {
    return 'خط $name ($code)';
  }

  @override
  String get incidentType => 'نوع الحادثة';

  @override
  String get descriptionOptional => 'تفاصيل (اختياري)';

  @override
  String get descriptionHint =>
      'مثال: أكثر من 20 دقيقة انتظار في محطة الجمهورية...';

  @override
  String get publishReport => 'نشر البلاغ';

  @override
  String get submitting => 'جارٍ الإرسال...';

  @override
  String get reportShared => 'تم مشاركة البلاغ مع المجتمع!';

  @override
  String reportError(String error) {
    return 'خطأ في الإرسال: $error';
  }

  @override
  String get pleaseSelectLine => 'يرجى اختيار خط';

  @override
  String get pleaseChooseLine => 'يرجى اختيار خط';

  @override
  String get anonymousTraveler => 'مسافر مجهول';

  @override
  String get defaultAuthorName => 'مسافر واصلني';

  @override
  String linesLoadingError(String error) {
    return 'خطأ في تحميل الخطوط: $error';
  }

  @override
  String get reportTypeDelay => 'تأخير / انتظار';

  @override
  String get reportTypeCrowded => 'ازدحام شديد';

  @override
  String get reportTypeBreakdown => 'عطل / حادثة';

  @override
  String get reportTypeInterruption => 'انقطاع الخدمة';

  @override
  String get reportTypeOther => 'أخرى';

  @override
  String get justNow => 'الآن';

  @override
  String minutesAgo(int count) {
    return 'منذ $count دقيقة';
  }

  @override
  String hoursAgo(int count) {
    return 'منذ $count ساعة';
  }

  @override
  String get liveMapTab => 'الخريطة المباشرة';

  @override
  String get stationsTab => 'المحطات';

  @override
  String get schedulesTab => 'المواعيد';

  @override
  String get noVehiclesOnLine => 'لا توجد مركبات تعمل على هذا الخط حالياً.';

  @override
  String etaArrivingIn(int minutes) {
    return 'يصل خلال ~$minutes د';
  }

  @override
  String get etaAtStop => 'عند المحطة';

  @override
  String get nextStop => 'المحطة القادمة';

  @override
  String estimatedArrival(String time) {
    return 'الوصول المتوقع عند $time';
  }

  @override
  String get remainingWaitTime => 'الوقت المتبقي للوصول';

  @override
  String get stopPassed => 'تمت المغادرة';

  @override
  String incomingVehicleEta(int minutes, String time) {
    return 'خلال ~$minutes د ($time)';
  }

  @override
  String get searchLinesHint => 'ابحث عن خط (الاسم، الرمز)...';

  @override
  String get searchStationsHint => 'ابحث عن محطة...';

  @override
  String noSearchResults(String query) {
    return 'لا توجد نتائج لـ \"$query\"';
  }

  @override
  String get clearSearch => 'مسح البحث';

  @override
  String get tripPlanner => 'خط الرحلة';

  @override
  String get tripPlannerTitle => 'مخطط الرحلات ومسارات النقل';

  @override
  String get departureStation => 'محطة الانطلاق';

  @override
  String get arrivalStation => 'محطة الوصول';

  @override
  String get selectDeparture => 'اختر محطة الانطلاق';

  @override
  String get selectArrival => 'اختر محطة الوصول';

  @override
  String get swapStations => 'عكس الانطلاق والوصول';

  @override
  String get findRoute => 'البحث عن مسار';

  @override
  String get directRoute => 'مباشر';

  @override
  String transferCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تحويلات',
      one: 'تحويل واحد',
      zero: 'مباشر',
    );
    return '$_temp0';
  }

  @override
  String transferAt(String station) {
    return 'تبديل المحطة في $station';
  }

  @override
  String boardLine(String type, String code, String destination) {
    return 'اركب $type $code باتجاه $destination';
  }

  @override
  String getOffAt(String station) {
    return 'النزول في $station';
  }

  @override
  String stopsDuration(int stops, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      stops,
      locale: localeName,
      other: '$stops محطات (~$minutes د)',
      one: 'محطة واحدة (~$minutes د)',
    );
    return '$_temp0';
  }

  @override
  String get noRouteFound => 'لم يتم العثور على مسار بين هاتين المحطتين.';

  @override
  String get sameStationSelected => 'محطة الانطلاق والوصول متطابقتان.';

  @override
  String get selectBothStations => 'يرجى تحديد محطة الانطلاق ومحطة الوصول.';

  @override
  String get adminDashboard => 'لوحة الإدارة';

  @override
  String get adminDashboardSubtitle => 'مراجعة المواعيد وبلاغات الحوادث';

  @override
  String get pendingSchedules => 'مواعيد معلقة';

  @override
  String get noPendingSchedules => 'لا توجد مواعيد معلقة للمراجعة';

  @override
  String get approve => 'موافقة';

  @override
  String get reject => 'رفض';

  @override
  String get scheduleApproved => 'تمت الموافقة على الموعد بنجاح';

  @override
  String get scheduleRejected => 'تم رفض الموعد';

  @override
  String get reportsModeration => 'بلاغات الحوادث';

  @override
  String get noReportsToModerate => 'لا توجد بلاغات نشطة';

  @override
  String get dismissReport => 'حذف';

  @override
  String get reportDismissed => 'تم حذف البلاغ';

  @override
  String get accessDenied => 'الوصول مقتصر على المشرفين.';

  @override
  String submittedBy(String name) {
    return 'مقدم من $name';
  }

  @override
  String get waselniAdmin => 'إدارة وصلني';

  @override
  String get welcomeAdministrator => 'مرحبًا، أيها المشرف';

  @override
  String get awaitingReview => 'في انتظار المراجعة';

  @override
  String get requireAttention => 'تتطلب الانتباه';

  @override
  String get moderationCenter => 'مركز المراقبة والإشراف';

  @override
  String get scheduleModeration => 'مراجعة المواعيد';

  @override
  String get scheduleModerationDesc => 'التحقق من المواعيد المقترحة من المجتمع';

  @override
  String get incidentModeration => 'مراقبة البلاغات والحوادث';

  @override
  String get incidentModerationDesc => 'متابعة التأخيرات والأعطال والازدحام';

  @override
  String get userManagement => 'إدارة المستخدمين';

  @override
  String get userManagementDesc => 'عرض حسابات المستخدمين وإدارة حالتهم';

  @override
  String get rejectionReason => 'سبب الرفض';

  @override
  String get rejectionReasonHint => 'مثال: موعد غير دقيق، مكرر...';

  @override
  String get rejectScheduleDialogTitle => 'رفض مقترح الموعد';

  @override
  String get confirmReject => 'تأكيد الرفض';

  @override
  String get active => 'نشط';

  @override
  String get inactive => 'معطل';

  @override
  String get searchUsersHint => 'بحث بالاسم أو البريد الإلكتروني...';

  @override
  String get reputation => 'السمعة';

  @override
  String get deactivateAccount => 'تعطيل';

  @override
  String get activateAccount => 'تفعيل';

  @override
  String get userStatusUpdated => 'تم تحديث حالة الحساب';

  @override
  String get all => 'الكل';

  @override
  String get filterStatus => 'تصفية حسب الحالة';

  @override
  String get pending => 'معلق';

  @override
  String get approved => 'مقبول';

  @override
  String get rejected => 'مرفوض';

  @override
  String get switchToPassenger => 'وضع المسافر';

  @override
  String itemsPendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count معلقة',
      one: '1 معلق',
      zero: '0 معلق',
    );
    return '$_temp0';
  }

  @override
  String usersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مستخدمين',
      one: 'مستخدم واحد',
      zero: '0 مستخدم',
    );
    return '$_temp0';
  }

  @override
  String get liveIncidentsTab => 'الحوادث';

  @override
  String get noIncidentsOnLine => 'لا توجد حوادث مسجلة على هذا الخط.';

  @override
  String get trafficFluid => 'حركة المرور عادية وسلسة';

  @override
  String get reportIncidentForLine => 'الإبلاغ عن حادث على هذا الخط';

  @override
  String lineIncidentsActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count حوادث جارية على هذا الخط',
      one: 'حادث واحد جارٍ على هذا الخط',
    );
    return '$_temp0';
  }

  @override
  String get adminNotificationCenter => 'مركز الإشعارات';

  @override
  String get adminNotificationCenterDesc =>
      'بث إعلانات عامة أو موجهة للمسافرين';

  @override
  String notificationsBroadcastsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count إعلانات',
      one: 'إعلان واحد',
      zero: '0 إعلان',
    );
    return '$_temp0';
  }

  @override
  String get history => 'السجل';

  @override
  String get newBroadcast => 'إعلان جديد';

  @override
  String get broadcastAudience => 'الجمهور المستهدف';

  @override
  String get audienceAll => 'جميع المسافرين';

  @override
  String get audienceLine => 'حسب خط محدد';

  @override
  String get broadcastTitle => 'عنوان الإعلان';

  @override
  String get broadcastTitleHint => 'مثال: صيانة في الشبكة، تنبيه جوي...';

  @override
  String get broadcastBody => 'نص الإعلان';

  @override
  String get broadcastBodyHint => 'تفاصيل للمسافرين...';

  @override
  String get previewNotification => 'معاينة الإشعار';

  @override
  String get sendBroadcast => 'بث الإعلان';

  @override
  String get confirmBroadcastTitle => 'تأكيد البث';

  @override
  String get confirmBroadcastMessage =>
      'هل أنت متأكد من رغبتك في إرسال هذا الإشعار؟';

  @override
  String get broadcastSentSuccess => 'تم بث الإعلان بنجاح';

  @override
  String get noBroadcasts => 'لا توجد إعلانات إدارية مرسلة';

  @override
  String deliveredCount(int count) {
    return '$count تم استلامها';
  }

  @override
  String failedCount(int count) {
    return '$count فشل';
  }

  @override
  String get requiredField => 'هذا الحقل إجباري';

  @override
  String get loading => 'جارٍ التحميل...';
}
