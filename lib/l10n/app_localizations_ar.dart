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
  String get departureTime => 'وقت المغادرة';

  @override
  String get operatingDays => 'أيام التشغيل';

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
}
