import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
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
  ];

  /// No description provided for @appName.
  ///
  /// In ar, this message translates to:
  /// **'رجال الفجر'**
  String get appName;

  /// No description provided for @ok.
  ///
  /// In ar, this message translates to:
  /// **'حسنًا'**
  String get ok;

  /// No description provided for @cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get save;

  /// No description provided for @close.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق'**
  String get close;

  /// No description provided for @done.
  ///
  /// In ar, this message translates to:
  /// **'تم'**
  String get done;

  /// No description provided for @next.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get next;

  /// No description provided for @back.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get back;

  /// No description provided for @skip.
  ///
  /// In ar, this message translates to:
  /// **'تخطٍّ'**
  String get skip;

  /// No description provided for @start.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ'**
  String get start;

  /// No description provided for @edit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get delete;

  /// No description provided for @share.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة'**
  String get share;

  /// No description provided for @copy.
  ///
  /// In ar, this message translates to:
  /// **'نسخ'**
  String get copy;

  /// No description provided for @retry.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get retry;

  /// No description provided for @enable.
  ///
  /// In ar, this message translates to:
  /// **'تفعيل'**
  String get enable;

  /// No description provided for @loading.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التحميل…'**
  String get loading;

  /// No description provided for @errorGeneric.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ غير متوقع، حاول مرة أخرى.'**
  String get errorGeneric;

  /// No description provided for @minutesShort.
  ///
  /// In ar, this message translates to:
  /// **'{n} د'**
  String minutesShort(Object n);

  /// No description provided for @minutesBefore.
  ///
  /// In ar, this message translates to:
  /// **'{n} دقيقة قبل الأذان'**
  String minutesBefore(Object n);

  /// No description provided for @atAdhan.
  ///
  /// In ar, this message translates to:
  /// **'عند الأذان'**
  String get atAdhan;

  /// No description provided for @navHome.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get navHome;

  /// No description provided for @navQuran.
  ///
  /// In ar, this message translates to:
  /// **'القرآن'**
  String get navQuran;

  /// No description provided for @navAdhkar.
  ///
  /// In ar, this message translates to:
  /// **'الأذكار'**
  String get navAdhkar;

  /// No description provided for @navAlarms.
  ///
  /// In ar, this message translates to:
  /// **'المنبهات'**
  String get navAlarms;

  /// No description provided for @navStats.
  ///
  /// In ar, this message translates to:
  /// **'الإحصاءات'**
  String get navStats;

  /// No description provided for @prayerFajr.
  ///
  /// In ar, this message translates to:
  /// **'الفجر'**
  String get prayerFajr;

  /// No description provided for @prayerSunrise.
  ///
  /// In ar, this message translates to:
  /// **'الشروق'**
  String get prayerSunrise;

  /// No description provided for @prayerDhuhr.
  ///
  /// In ar, this message translates to:
  /// **'الظهر'**
  String get prayerDhuhr;

  /// No description provided for @prayerAsr.
  ///
  /// In ar, this message translates to:
  /// **'العصر'**
  String get prayerAsr;

  /// No description provided for @prayerMaghrib.
  ///
  /// In ar, this message translates to:
  /// **'المغرب'**
  String get prayerMaghrib;

  /// No description provided for @prayerIsha.
  ///
  /// In ar, this message translates to:
  /// **'العشاء'**
  String get prayerIsha;

  /// No description provided for @greetingNight.
  ///
  /// In ar, this message translates to:
  /// **'ليلة هانئة… والفجر قريب'**
  String get greetingNight;

  /// No description provided for @greetingMorning.
  ///
  /// In ar, this message translates to:
  /// **'صباح النور والبركة'**
  String get greetingMorning;

  /// No description provided for @greetingEvening.
  ///
  /// In ar, this message translates to:
  /// **'مساء الطمأنينة'**
  String get greetingEvening;

  /// No description provided for @nextPrayer.
  ///
  /// In ar, this message translates to:
  /// **'الصلاة القادمة'**
  String get nextPrayer;

  /// No description provided for @nextPrayerIn.
  ///
  /// In ar, this message translates to:
  /// **'{name} بعد'**
  String nextPrayerIn(Object name);

  /// No description provided for @todayPrayers.
  ///
  /// In ar, this message translates to:
  /// **'صلوات اليوم'**
  String get todayPrayers;

  /// No description provided for @fajrCheckin.
  ///
  /// In ar, this message translates to:
  /// **'سجّل صلاة الفجر'**
  String get fajrCheckin;

  /// No description provided for @checkinTitle.
  ///
  /// In ar, this message translates to:
  /// **'أين أدّيت صلاة الفجر اليوم؟'**
  String get checkinTitle;

  /// No description provided for @checkinAtMosque.
  ///
  /// In ar, this message translates to:
  /// **'في المسجد'**
  String get checkinAtMosque;

  /// No description provided for @checkinAtMosqueDesc.
  ///
  /// In ar, this message translates to:
  /// **'تُحتسب في سلسلة المسجد'**
  String get checkinAtMosqueDesc;

  /// No description provided for @checkinAtHome.
  ///
  /// In ar, this message translates to:
  /// **'في البيت'**
  String get checkinAtHome;

  /// No description provided for @checkinAtHomeDesc.
  ///
  /// In ar, this message translates to:
  /// **'تُحتسب صلاة، لا تدخل سلسلة المسجد'**
  String get checkinAtHomeDesc;

  /// No description provided for @checkinNotYet.
  ///
  /// In ar, this message translates to:
  /// **'لم يؤذَّن للفجر بعد. التسجيل يبدأ من الأذان.'**
  String get checkinNotYet;

  /// No description provided for @checkinLateNote.
  ///
  /// In ar, this message translates to:
  /// **'مرّ وقت الشروق: ستُسجَّل متأخرة ولا تدخل سلسلة المسجد. المهم أنك صليت، والغد فرصة جديدة.'**
  String get checkinLateNote;

  /// No description provided for @checkedInMosque.
  ///
  /// In ar, this message translates to:
  /// **'صلّيت الفجر في بيت الله اليوم، هنيئًا لك'**
  String get checkedInMosque;

  /// No description provided for @checkedInHome.
  ///
  /// In ar, this message translates to:
  /// **'صلّيت الفجر اليوم، تقبّل الله منك'**
  String get checkedInHome;

  /// No description provided for @checkedInLate.
  ///
  /// In ar, this message translates to:
  /// **'سُجّلت صلاة الفجر متأخرة'**
  String get checkedInLate;

  /// No description provided for @streakDays.
  ///
  /// In ar, this message translates to:
  /// **'{n} يوم'**
  String streakDays(Object n);

  /// No description provided for @currentStreak.
  ///
  /// In ar, this message translates to:
  /// **'السلسلة الحالية'**
  String get currentStreak;

  /// No description provided for @longestStreak.
  ///
  /// In ar, this message translates to:
  /// **'أطول سلسلة'**
  String get longestStreak;

  /// No description provided for @quickActions.
  ///
  /// In ar, this message translates to:
  /// **'اختصارات'**
  String get quickActions;

  /// No description provided for @nearestMosque.
  ///
  /// In ar, this message translates to:
  /// **'أقرب مسجد'**
  String get nearestMosque;

  /// No description provided for @continueReading.
  ///
  /// In ar, this message translates to:
  /// **'أكمل القراءة'**
  String get continueReading;

  /// No description provided for @wirdProgress.
  ///
  /// In ar, this message translates to:
  /// **'ورد الختمة'**
  String get wirdProgress;

  /// No description provided for @qibla.
  ///
  /// In ar, this message translates to:
  /// **'القبلة'**
  String get qibla;

  /// No description provided for @challenge.
  ///
  /// In ar, this message translates to:
  /// **'التحدي'**
  String get challenge;

  /// No description provided for @achievements.
  ///
  /// In ar, this message translates to:
  /// **'الإنجازات'**
  String get achievements;

  /// No description provided for @shareCard.
  ///
  /// In ar, this message translates to:
  /// **'بطاقة مشاركة'**
  String get shareCard;

  /// No description provided for @dailyMessageTitle.
  ///
  /// In ar, this message translates to:
  /// **'نورٌ لقلبك اليوم'**
  String get dailyMessageTitle;

  /// No description provided for @hijriSuffix.
  ///
  /// In ar, this message translates to:
  /// **'هـ'**
  String get hijriSuffix;

  /// No description provided for @celebrateTitle.
  ///
  /// In ar, this message translates to:
  /// **'تقبّل الله منك'**
  String get celebrateTitle;

  /// No description provided for @celebrateBody.
  ///
  /// In ar, this message translates to:
  /// **'خطوةٌ جديدة في طريق النور مع رجال الفجر'**
  String get celebrateBody;

  /// No description provided for @tooFar.
  ///
  /// In ar, this message translates to:
  /// **'يبدو أنك على بعد {m} متر من مسجدك. سجّل وأنت في المسجد، أو اختر «في البيت».'**
  String tooFar(String m);

  /// No description provided for @locationUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحديد موقعك الآن للتحقق من القرب.'**
  String get locationUnavailable;

  /// No description provided for @noLocationBanner.
  ///
  /// In ar, this message translates to:
  /// **'حدّد مدينتك لمواقيت دقيقة'**
  String get noLocationBanner;

  /// No description provided for @setLocation.
  ///
  /// In ar, this message translates to:
  /// **'تحديد الموقع'**
  String get setLocation;

  /// No description provided for @markPrayer.
  ///
  /// In ar, this message translates to:
  /// **'صلاة {name}'**
  String markPrayer(Object name);

  /// No description provided for @statusOnTime.
  ///
  /// In ar, this message translates to:
  /// **'في وقتها'**
  String get statusOnTime;

  /// No description provided for @statusLate.
  ///
  /// In ar, this message translates to:
  /// **'متأخرة'**
  String get statusLate;

  /// No description provided for @statusNone.
  ///
  /// In ar, this message translates to:
  /// **'لم تُسجَّل'**
  String get statusNone;

  /// No description provided for @inCongregation.
  ///
  /// In ar, this message translates to:
  /// **'في جماعة'**
  String get inCongregation;

  /// No description provided for @hijriMonth.
  ///
  /// In ar, this message translates to:
  /// **'{month, select, 1{محرم} 2{صفر} 3{ربيع الأول} 4{ربيع الآخر} 5{جمادى الأولى} 6{جمادى الآخرة} 7{رجب} 8{شعبان} 9{رمضان} 10{شوال} 11{ذو القعدة} 12{ذو الحجة} other{}}'**
  String hijriMonth(String month);

  /// No description provided for @obWelcomeTitle.
  ///
  /// In ar, this message translates to:
  /// **'أهلًا بك في رجال الفجر'**
  String get obWelcomeTitle;

  /// No description provided for @obWelcomeBody.
  ///
  /// In ar, this message translates to:
  /// **'رفيقك كل يوم لتستيقظ للفجر، وتمشي إلى المسجد، وتثبت مع إخوانك في حملة «رجال الفجر». أذان بأصوات قريبة من قلبك، ومواقيت دقيقة بلا إنترنت، وأذكار، ومصحف كامل.'**
  String get obWelcomeBody;

  /// No description provided for @obLocationTitle.
  ///
  /// In ar, this message translates to:
  /// **'موقعك لحساب المواقيت'**
  String get obLocationTitle;

  /// No description provided for @obLocationBody.
  ///
  /// In ar, this message translates to:
  /// **'نحسب المواقيت على جهازك فقط. لا نرسل موقعك لأي جهة.'**
  String get obLocationBody;

  /// No description provided for @useGps.
  ///
  /// In ar, this message translates to:
  /// **'استخدم موقعي الحالي'**
  String get useGps;

  /// No description provided for @chooseCity.
  ///
  /// In ar, this message translates to:
  /// **'اختر مدينة يدويًا'**
  String get chooseCity;

  /// No description provided for @obPermsTitle.
  ///
  /// In ar, this message translates to:
  /// **'أذونات المنبه'**
  String get obPermsTitle;

  /// No description provided for @obPermsBody.
  ///
  /// In ar, this message translates to:
  /// **'لكي يرن المنبه في موعده حتى والهاتف مقفل، نحتاج بعض الأذونات. يمكنك تغييرها لاحقًا.'**
  String get obPermsBody;

  /// No description provided for @permNotifications.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get permNotifications;

  /// No description provided for @permNotificationsDesc.
  ///
  /// In ar, this message translates to:
  /// **'لإظهار المنبه والتذكيرات'**
  String get permNotificationsDesc;

  /// No description provided for @permExact.
  ///
  /// In ar, this message translates to:
  /// **'المنبهات الدقيقة'**
  String get permExact;

  /// No description provided for @permExactDesc.
  ///
  /// In ar, this message translates to:
  /// **'ليرن المنبه في الدقيقة المحددة تمامًا'**
  String get permExactDesc;

  /// No description provided for @permBattery.
  ///
  /// In ar, this message translates to:
  /// **'استثناء توفير البطارية'**
  String get permBattery;

  /// No description provided for @permBatteryDesc.
  ///
  /// In ar, this message translates to:
  /// **'حتى لا يوقف النظام المنبه أثناء النوم'**
  String get permBatteryDesc;

  /// No description provided for @permAtt.
  ///
  /// In ar, this message translates to:
  /// **'الإعلانات المخصّصة'**
  String get permAtt;

  /// No description provided for @permAttDesc.
  ///
  /// In ar, this message translates to:
  /// **'اختياري: يساعد على دعم التطبيق مجانًا'**
  String get permAttDesc;

  /// No description provided for @grant.
  ///
  /// In ar, this message translates to:
  /// **'سماح'**
  String get grant;

  /// No description provided for @granted.
  ///
  /// In ar, this message translates to:
  /// **'تم'**
  String get granted;

  /// No description provided for @obAlarmsTitle.
  ///
  /// In ar, this message translates to:
  /// **'اختر منبهاتك'**
  String get obAlarmsTitle;

  /// No description provided for @obAlarmsBody.
  ///
  /// In ar, this message translates to:
  /// **'حدّد متى تريد الاستيقاظ قبل الأذان.'**
  String get obAlarmsBody;

  /// No description provided for @myMosque.
  ///
  /// In ar, this message translates to:
  /// **'مسجدي'**
  String get myMosque;

  /// No description provided for @myMosqueDesc.
  ///
  /// In ar, this message translates to:
  /// **'اختياري: احفظ موقع مسجدك للتحقق من القرب عند التسجيل (يتم على جهازك فقط).'**
  String get myMosqueDesc;

  /// No description provided for @setMosqueHere.
  ///
  /// In ar, this message translates to:
  /// **'أنا في المسجد الآن، احفظه'**
  String get setMosqueHere;

  /// No description provided for @mosqueSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ مسجدك'**
  String get mosqueSaved;

  /// No description provided for @finish.
  ///
  /// In ar, this message translates to:
  /// **'لنبدأ'**
  String get finish;

  /// No description provided for @locationDenied.
  ///
  /// In ar, this message translates to:
  /// **'لم يُسمح بالوصول إلى الموقع. اختر مدينتك يدويًا.'**
  String get locationDenied;

  /// No description provided for @locationServiceOff.
  ///
  /// In ar, this message translates to:
  /// **'خدمة الموقع مغلقة. فعّلها أو اختر مدينتك يدويًا.'**
  String get locationServiceOff;

  /// No description provided for @exactAlarmExplainTitle.
  ///
  /// In ar, this message translates to:
  /// **'لماذا المنبهات الدقيقة؟'**
  String get exactAlarmExplainTitle;

  /// No description provided for @exactAlarmExplainBody.
  ///
  /// In ar, this message translates to:
  /// **'أندرويد يؤخر المنبهات العادية لتوفير البطارية. هذا الإذن يضمن أن يرن منبه الفجر في وقته بالضبط. ستُفتح صفحة الإعدادات: فعّل «السماح بضبط المنبهات والتذكيرات».'**
  String get exactAlarmExplainBody;

  /// No description provided for @cityPickerTitle.
  ///
  /// In ar, this message translates to:
  /// **'اختر مدينتك'**
  String get cityPickerTitle;

  /// No description provided for @searchCity.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن محافظة'**
  String get searchCity;

  /// No description provided for @customCity.
  ///
  /// In ar, this message translates to:
  /// **'مدينة أو إحداثيات مخصصة'**
  String get customCity;

  /// No description provided for @cityName.
  ///
  /// In ar, this message translates to:
  /// **'اسم المكان'**
  String get cityName;

  /// No description provided for @latitude.
  ///
  /// In ar, this message translates to:
  /// **'خط العرض'**
  String get latitude;

  /// No description provided for @longitude.
  ///
  /// In ar, this message translates to:
  /// **'خط الطول'**
  String get longitude;

  /// No description provided for @invalidCoords.
  ///
  /// In ar, this message translates to:
  /// **'إحداثيات غير صحيحة'**
  String get invalidCoords;

  /// No description provided for @alarmsTitle.
  ///
  /// In ar, this message translates to:
  /// **'المنبهات'**
  String get alarmsTitle;

  /// No description provided for @alarmFor.
  ///
  /// In ar, this message translates to:
  /// **'منبه {name}'**
  String alarmFor(Object name);

  /// No description provided for @minutesBeforeAdhan.
  ///
  /// In ar, this message translates to:
  /// **'قبل الأذان بـ'**
  String get minutesBeforeAdhan;

  /// No description provided for @sound.
  ///
  /// In ar, this message translates to:
  /// **'النغمة'**
  String get sound;

  /// No description provided for @soundName.
  ///
  /// In ar, this message translates to:
  /// **'{id, select, adhan_random{الأذان — صوت مختلف كل مرة} adhan1{الأذان — الصوت الأول} adhan2{الأذان — الصوت الثاني} adhan3{الأذان — الصوت الثالث} dawn{فجر هادئ} breeze{نسيم} chime{أجراس} other{نغمة}}'**
  String soundName(String id);

  /// No description provided for @vibrate.
  ///
  /// In ar, this message translates to:
  /// **'اهتزاز'**
  String get vibrate;

  /// No description provided for @snooze.
  ///
  /// In ar, this message translates to:
  /// **'غفوة'**
  String get snooze;

  /// No description provided for @snoozeDesc.
  ///
  /// In ar, this message translates to:
  /// **'5 دقائق، مرتين بحد أقصى'**
  String get snoozeDesc;

  /// No description provided for @remindersTitle.
  ///
  /// In ar, this message translates to:
  /// **'تذكيرات بالإشعار'**
  String get remindersTitle;

  /// No description provided for @dhuhrReminder.
  ///
  /// In ar, this message translates to:
  /// **'تذكير الظهر'**
  String get dhuhrReminder;

  /// No description provided for @ishaReminder.
  ///
  /// In ar, this message translates to:
  /// **'تذكير العشاء'**
  String get ishaReminder;

  /// No description provided for @reminderDesc.
  ///
  /// In ar, this message translates to:
  /// **'إشعار عند الأذان (بدون منبه)'**
  String get reminderDesc;

  /// No description provided for @upcomingAlarms.
  ///
  /// In ar, this message translates to:
  /// **'المنبهات القادمة'**
  String get upcomingAlarms;

  /// No description provided for @noUpcoming.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد منبهات مفعّلة. فعّل منبه الفجر بالأعلى.'**
  String get noUpcoming;

  /// No description provided for @testAlarm.
  ///
  /// In ar, this message translates to:
  /// **'تجربة المنبه بعد 10 ثوانٍ'**
  String get testAlarm;

  /// No description provided for @testAlarmScheduled.
  ///
  /// In ar, this message translates to:
  /// **'سيرن المنبه بعد 10 ثوانٍ. يمكنك قفل الشاشة للتجربة.'**
  String get testAlarmScheduled;

  /// No description provided for @alarmNotRinging.
  ///
  /// In ar, this message translates to:
  /// **'المنبه لا يرن؟'**
  String get alarmNotRinging;

  /// No description provided for @stopChallengeTitle.
  ///
  /// In ar, this message translates to:
  /// **'تحدي الإيقاف (ضد النوم مرة أخرى)'**
  String get stopChallengeTitle;

  /// No description provided for @stopNone.
  ///
  /// In ar, this message translates to:
  /// **'بدون'**
  String get stopNone;

  /// No description provided for @stopHold.
  ///
  /// In ar, this message translates to:
  /// **'اضغط مطولًا 3 ثوانٍ'**
  String get stopHold;

  /// No description provided for @stopMath.
  ///
  /// In ar, this message translates to:
  /// **'حل مسألة جمع'**
  String get stopMath;

  /// No description provided for @nextScheduledAt.
  ///
  /// In ar, this message translates to:
  /// **'{date} · {time}'**
  String nextScheduledAt(Object date, Object time);

  /// No description provided for @diagTitle.
  ///
  /// In ar, this message translates to:
  /// **'المنبه لا يرن؟'**
  String get diagTitle;

  /// No description provided for @diagIntro.
  ///
  /// In ar, this message translates to:
  /// **'افحص هذه النقاط بالترتيب. كل نقطة حمراء لها زر يفتح الإعداد الصحيح.'**
  String get diagIntro;

  /// No description provided for @diagNotifications.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات مسموحة'**
  String get diagNotifications;

  /// No description provided for @diagExact.
  ///
  /// In ar, this message translates to:
  /// **'المنبهات الدقيقة مسموحة'**
  String get diagExact;

  /// No description provided for @diagBattery.
  ///
  /// In ar, this message translates to:
  /// **'التطبيق مستثنى من توفير البطارية'**
  String get diagBattery;

  /// No description provided for @diagDnd.
  ///
  /// In ar, this message translates to:
  /// **'وضع «عدم الإزعاج» مغلق'**
  String get diagDnd;

  /// No description provided for @diagDndNote.
  ///
  /// In ar, this message translates to:
  /// **'المنبه يرن عادة حتى مع «عدم الإزعاج»، لكن بعض الأجهزة تكتمه.'**
  String get diagDndNote;

  /// No description provided for @diagFullScreen.
  ///
  /// In ar, this message translates to:
  /// **'السماح بالشاشة الكاملة فوق القفل'**
  String get diagFullScreen;

  /// No description provided for @diagFix.
  ///
  /// In ar, this message translates to:
  /// **'إصلاح'**
  String get diagFix;

  /// No description provided for @diagOk.
  ///
  /// In ar, this message translates to:
  /// **'سليم'**
  String get diagOk;

  /// No description provided for @diagOemNote.
  ///
  /// In ar, this message translates to:
  /// **'بعض الشركات (شاومي، أوبو، هواوي، سامسونج…) تغلق التطبيقات في الخلفية. فعّل «التشغيل التلقائي» للتطبيق من إعدادات الهاتف، ولا تغلقه من قائمة التطبيقات الحديثة.'**
  String get diagOemNote;

  /// No description provided for @diagIosNote.
  ///
  /// In ar, this message translates to:
  /// **'على آيفون لا يمكن لأي تطبيق (بدون صلاحيات خاصة من Apple) أن يرن كمنبه حقيقي إذا كان الهاتف على الوضع الصامت أو أُغلق التطبيق. لذلك نرسل 5 إشعارات متتالية بفاصل دقيقة بصوت واضح. اجعل الإشعارات «حساسة للوقت» مفعّلة، وأبقِ الرنين مفتوحًا، ولا تغلق التطبيق من مبدّل التطبيقات ليلًا.'**
  String get diagIosNote;

  /// No description provided for @openSettings.
  ///
  /// In ar, this message translates to:
  /// **'فتح الإعدادات'**
  String get openSettings;

  /// No description provided for @alarmRingTitle.
  ///
  /// In ar, this message translates to:
  /// **'حان وقت الاستيقاظ لصلاة {name}'**
  String alarmRingTitle(Object name);

  /// No description provided for @adhanAt.
  ///
  /// In ar, this message translates to:
  /// **'الأذان {time}'**
  String adhanAt(Object time);

  /// No description provided for @stopAlarm.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف'**
  String get stopAlarm;

  /// No description provided for @holdToStop.
  ///
  /// In ar, this message translates to:
  /// **'اضغط مطولًا للإيقاف'**
  String get holdToStop;

  /// No description provided for @solveToStop.
  ///
  /// In ar, this message translates to:
  /// **'{a} + {b} = ؟'**
  String solveToStop(Object a, Object b);

  /// No description provided for @wrongAnswer.
  ///
  /// In ar, this message translates to:
  /// **'حاول مرة أخرى'**
  String get wrongAnswer;

  /// No description provided for @snoozeBtn.
  ///
  /// In ar, this message translates to:
  /// **'غفوة 5 دقائق ({left})'**
  String snoozeBtn(Object left);

  /// No description provided for @testAlarmTitle.
  ///
  /// In ar, this message translates to:
  /// **'تجربة المنبه'**
  String get testAlarmTitle;

  /// No description provided for @alarmStopped.
  ///
  /// In ar, this message translates to:
  /// **'صباح النور. توضّأ وامشِ إلى بيت الله بسكينة'**
  String get alarmStopped;

  /// No description provided for @channelReminders.
  ///
  /// In ar, this message translates to:
  /// **'تذكيرات الصلاة'**
  String get channelReminders;

  /// No description provided for @channelAdhkar.
  ///
  /// In ar, this message translates to:
  /// **'أذكار بعد الصلاة'**
  String get channelAdhkar;

  /// No description provided for @channelWird.
  ///
  /// In ar, this message translates to:
  /// **'تذكير الورد'**
  String get channelWird;

  /// No description provided for @alarmNotifTitle.
  ///
  /// In ar, this message translates to:
  /// **'منبه {name}'**
  String alarmNotifTitle(Object name);

  /// No description provided for @alarmNotifBody.
  ///
  /// In ar, this message translates to:
  /// **'الأذان الساعة {time}'**
  String alarmNotifBody(Object time);

  /// No description provided for @reminderNotifTitle.
  ///
  /// In ar, this message translates to:
  /// **'حان وقت صلاة {name}'**
  String reminderNotifTitle(Object name);

  /// No description provided for @adhkarNotifTitle.
  ///
  /// In ar, this message translates to:
  /// **'أذكار بعد صلاة {name}'**
  String adhkarNotifTitle(Object name);

  /// No description provided for @adhkarNotifBody.
  ///
  /// In ar, this message translates to:
  /// **'دقيقتان مع أذكار ما بعد الصلاة'**
  String get adhkarNotifBody;

  /// No description provided for @killTitle.
  ///
  /// In ar, this message translates to:
  /// **'قد لا يرن المنبه'**
  String get killTitle;

  /// No description provided for @killBody.
  ///
  /// In ar, this message translates to:
  /// **'أُغلق التطبيق. افتحه مرة أخرى ليعمل المنبه.'**
  String get killBody;

  /// No description provided for @wirdNotifTitle.
  ///
  /// In ar, this message translates to:
  /// **'وردك اليوم'**
  String get wirdNotifTitle;

  /// No description provided for @wirdNotifBody.
  ///
  /// In ar, this message translates to:
  /// **'صفحات قليلة تقربك من ختم القرآن'**
  String get wirdNotifBody;

  /// No description provided for @adhkarTitle.
  ///
  /// In ar, this message translates to:
  /// **'الأذكار'**
  String get adhkarTitle;

  /// No description provided for @afterPrayer.
  ///
  /// In ar, this message translates to:
  /// **'أذكار بعد الصلاة'**
  String get afterPrayer;

  /// No description provided for @afterPrayerFor.
  ///
  /// In ar, this message translates to:
  /// **'أذكار بعد {name}'**
  String afterPrayerFor(Object name);

  /// No description provided for @morningAdhkar.
  ///
  /// In ar, this message translates to:
  /// **'أذكار الصباح'**
  String get morningAdhkar;

  /// No description provided for @eveningAdhkar.
  ///
  /// In ar, this message translates to:
  /// **'أذكار المساء'**
  String get eveningAdhkar;

  /// No description provided for @freeTasbih.
  ///
  /// In ar, this message translates to:
  /// **'المسبحة'**
  String get freeTasbih;

  /// No description provided for @tapToCount.
  ///
  /// In ar, this message translates to:
  /// **'اضغط للعدّ'**
  String get tapToCount;

  /// No description provided for @countOf.
  ///
  /// In ar, this message translates to:
  /// **'{c} / {t}'**
  String countOf(Object c, Object t);

  /// No description provided for @adhkarDone.
  ///
  /// In ar, this message translates to:
  /// **'أتممت أذكارك، جعلها الله نورًا لك'**
  String get adhkarDone;

  /// No description provided for @reset.
  ///
  /// In ar, this message translates to:
  /// **'تصفير'**
  String get reset;

  /// No description provided for @nextDhikr.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get nextDhikr;

  /// No description provided for @times.
  ///
  /// In ar, this message translates to:
  /// **'× {n}'**
  String times(Object n);

  /// No description provided for @adhkarSourceNote.
  ///
  /// In ar, this message translates to:
  /// **'النصوص من «حصن المسلم» والمصادر المذكورة تحت كل ذكر.'**
  String get adhkarSourceNote;

  /// No description provided for @choosePrayer.
  ///
  /// In ar, this message translates to:
  /// **'اختر الصلاة'**
  String get choosePrayer;

  /// No description provided for @sabahMasaHint.
  ///
  /// In ar, this message translates to:
  /// **'بعد الفجر: أذكار الصباح · بعد المغرب (أو العصر): أذكار المساء'**
  String get sabahMasaHint;

  /// No description provided for @quranTitle.
  ///
  /// In ar, this message translates to:
  /// **'القرآن الكريم'**
  String get quranTitle;

  /// No description provided for @tabSurahs.
  ///
  /// In ar, this message translates to:
  /// **'السور'**
  String get tabSurahs;

  /// No description provided for @tabJuz.
  ///
  /// In ar, this message translates to:
  /// **'الأجزاء'**
  String get tabJuz;

  /// No description provided for @tabHizb.
  ///
  /// In ar, this message translates to:
  /// **'الأحزاب'**
  String get tabHizb;

  /// No description provided for @tabPages.
  ///
  /// In ar, this message translates to:
  /// **'الصفحات'**
  String get tabPages;

  /// No description provided for @searchQuran.
  ///
  /// In ar, this message translates to:
  /// **'البحث في القرآن'**
  String get searchQuran;

  /// No description provided for @searchSurahHint.
  ///
  /// In ar, this message translates to:
  /// **'اسم السورة أو رقمها'**
  String get searchSurahHint;

  /// No description provided for @surahInfo.
  ///
  /// In ar, this message translates to:
  /// **'{type} · {count} آية'**
  String surahInfo(Object type, Object count);

  /// No description provided for @meccan.
  ///
  /// In ar, this message translates to:
  /// **'مكية'**
  String get meccan;

  /// No description provided for @medinan.
  ///
  /// In ar, this message translates to:
  /// **'مدنية'**
  String get medinan;

  /// No description provided for @juzN.
  ///
  /// In ar, this message translates to:
  /// **'الجزء {n}'**
  String juzN(Object n);

  /// No description provided for @hizbN.
  ///
  /// In ar, this message translates to:
  /// **'الحزب {n}'**
  String hizbN(Object n);

  /// No description provided for @pageN.
  ///
  /// In ar, this message translates to:
  /// **'صفحة {n}'**
  String pageN(Object n);

  /// No description provided for @continueReadingAt.
  ///
  /// In ar, this message translates to:
  /// **'{surah} · آية {ayah}'**
  String continueReadingAt(Object surah, Object ayah);

  /// No description provided for @noLastRead.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ القراءة من الفاتحة'**
  String get noLastRead;

  /// No description provided for @bookmarks.
  ///
  /// In ar, this message translates to:
  /// **'العلامات'**
  String get bookmarks;

  /// No description provided for @noBookmarks.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد علامات بعد. اضغط مطولًا على أي آية لإضافة علامة.'**
  String get noBookmarks;

  /// No description provided for @addBookmark.
  ///
  /// In ar, this message translates to:
  /// **'إضافة علامة'**
  String get addBookmark;

  /// No description provided for @bookmarkNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة (اختياري)'**
  String get bookmarkNote;

  /// No description provided for @bookmarkAdded.
  ///
  /// In ar, this message translates to:
  /// **'تمت إضافة العلامة'**
  String get bookmarkAdded;

  /// No description provided for @copyAyah.
  ///
  /// In ar, this message translates to:
  /// **'نسخ الآية'**
  String get copyAyah;

  /// No description provided for @copied.
  ///
  /// In ar, this message translates to:
  /// **'تم النسخ'**
  String get copied;

  /// No description provided for @shareAyah.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة كبطاقة'**
  String get shareAyah;

  /// No description provided for @showTafsir.
  ///
  /// In ar, this message translates to:
  /// **'التفسير الميسر'**
  String get showTafsir;

  /// No description provided for @showTranslation.
  ///
  /// In ar, this message translates to:
  /// **'الترجمة الإنجليزية'**
  String get showTranslation;

  /// No description provided for @translationName.
  ///
  /// In ar, this message translates to:
  /// **'Sahih International'**
  String get translationName;

  /// No description provided for @fontSize.
  ///
  /// In ar, this message translates to:
  /// **'حجم الخط'**
  String get fontSize;

  /// No description provided for @keepScreenOn.
  ///
  /// In ar, this message translates to:
  /// **'إبقاء الشاشة مضاءة أثناء القراءة'**
  String get keepScreenOn;

  /// No description provided for @readerOptions.
  ///
  /// In ar, this message translates to:
  /// **'خيارات القراءة'**
  String get readerOptions;

  /// No description provided for @searchResults.
  ///
  /// In ar, this message translates to:
  /// **'{n} نتيجة'**
  String searchResults(Object n);

  /// No description provided for @searchEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد نتائج'**
  String get searchEmpty;

  /// No description provided for @searchHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب كلمة من آية (بدون تشكيل)'**
  String get searchHint;

  /// No description provided for @ayahRef.
  ///
  /// In ar, this message translates to:
  /// **'{surah} : {ayah}'**
  String ayahRef(Object surah, Object ayah);

  /// No description provided for @aboutQuranText.
  ///
  /// In ar, this message translates to:
  /// **'نص القرآن الكريم (الرسم العثماني) وبيانات السور والأجزاء والصفحات والترجمة والتفسير من مشروع تنزيل Tanzil.net، مستخدمة دون أي تعديل، بموجب رخصة المشاع الإبداعي (نسب المصنف 3.0). يرجى زيارة tanzil.net لمتابعة التحديثات.'**
  String get aboutQuranText;

  /// No description provided for @sourcesTitle.
  ///
  /// In ar, this message translates to:
  /// **'المصادر والتراخيص'**
  String get sourcesTitle;

  /// No description provided for @wirdTitle.
  ///
  /// In ar, this message translates to:
  /// **'ورد الختمة'**
  String get wirdTitle;

  /// No description provided for @wirdCreate.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ ختمة جديدة'**
  String get wirdCreate;

  /// No description provided for @wirdDays.
  ///
  /// In ar, this message translates to:
  /// **'{n} يوم'**
  String wirdDays(Object n);

  /// No description provided for @customDays.
  ///
  /// In ar, this message translates to:
  /// **'مدة مخصصة'**
  String get customDays;

  /// No description provided for @wirdToday.
  ///
  /// In ar, this message translates to:
  /// **'ورد اليوم'**
  String get wirdToday;

  /// No description provided for @wirdPortion.
  ///
  /// In ar, this message translates to:
  /// **'من صفحة {from} إلى {to}'**
  String wirdPortion(Object from, Object to);

  /// No description provided for @wirdMarkDone.
  ///
  /// In ar, this message translates to:
  /// **'أتممت ورد اليوم'**
  String get wirdMarkDone;

  /// No description provided for @wirdDoneToday.
  ///
  /// In ar, this message translates to:
  /// **'أتممت ورد اليوم، بارك الله فيك'**
  String get wirdDoneToday;

  /// No description provided for @wirdReminder.
  ///
  /// In ar, this message translates to:
  /// **'تذكير يومي'**
  String get wirdReminder;

  /// No description provided for @wirdCompleted.
  ///
  /// In ar, this message translates to:
  /// **'ما شاء الله! أتممت الختمة. تقبّل الله منك.'**
  String get wirdCompleted;

  /// No description provided for @wirdReset.
  ///
  /// In ar, this message translates to:
  /// **'إنهاء الخطة'**
  String get wirdReset;

  /// No description provided for @wirdPagesPerDay.
  ///
  /// In ar, this message translates to:
  /// **'{n} صفحة يوميًا (≈ {juz} جزء)'**
  String wirdPagesPerDay(Object n, Object juz);

  /// No description provided for @wirdNone.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد خطة ختمة بعد'**
  String get wirdNone;

  /// No description provided for @wirdRead.
  ///
  /// In ar, this message translates to:
  /// **'اقرأ الآن'**
  String get wirdRead;

  /// No description provided for @wirdDayOf.
  ///
  /// In ar, this message translates to:
  /// **'اليوم {d} من {t}'**
  String wirdDayOf(Object d, Object t);

  /// No description provided for @wirdCaughtUp.
  ///
  /// In ar, this message translates to:
  /// **'أنت على الموعد'**
  String get wirdCaughtUp;

  /// No description provided for @wirdBehind.
  ///
  /// In ar, this message translates to:
  /// **'متأخر {n} يوم — لا بأس، أكمل بهدوء'**
  String wirdBehind(Object n);

  /// No description provided for @wirdJuzRange.
  ///
  /// In ar, this message translates to:
  /// **'يبدأ في الجزء {n}'**
  String wirdJuzRange(Object n);

  /// No description provided for @challengeTitle.
  ///
  /// In ar, this message translates to:
  /// **'تحدي الفجر'**
  String get challengeTitle;

  /// No description provided for @challengeCampaign.
  ///
  /// In ar, this message translates to:
  /// **'حملة رجال الفجر'**
  String get challengeCampaign;

  /// No description provided for @challengeProgress.
  ///
  /// In ar, this message translates to:
  /// **'{done} من {total} يوم'**
  String challengeProgress(Object done, Object total);

  /// No description provided for @challengeLength.
  ///
  /// In ar, this message translates to:
  /// **'مدة التحدي'**
  String get challengeLength;

  /// No description provided for @challengeStart.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ البدء'**
  String get challengeStart;

  /// No description provided for @challengeEncourage.
  ///
  /// In ar, this message translates to:
  /// **'كل فجرٍ تشهده في المسجد خطوة نحو الهدف. استمر، فالله يرى سعيك'**
  String get challengeEncourage;

  /// No description provided for @challengeDone.
  ///
  /// In ar, this message translates to:
  /// **'أتممت التحدي! ثبتك الله.'**
  String get challengeDone;

  /// No description provided for @challengeDaysLeft.
  ///
  /// In ar, this message translates to:
  /// **'متبقٍ {n} يوم'**
  String challengeDaysLeft(Object n);

  /// No description provided for @statsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإحصاءات'**
  String get statsTitle;

  /// No description provided for @adherence.
  ///
  /// In ar, this message translates to:
  /// **'الالتزام'**
  String get adherence;

  /// No description provided for @week.
  ///
  /// In ar, this message translates to:
  /// **'أسبوع'**
  String get week;

  /// No description provided for @month.
  ///
  /// In ar, this message translates to:
  /// **'شهر'**
  String get month;

  /// No description provided for @allTime.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get allTime;

  /// No description provided for @fajrPrayed.
  ///
  /// In ar, this message translates to:
  /// **'صلاة الفجر'**
  String get fajrPrayed;

  /// No description provided for @atMosque.
  ///
  /// In ar, this message translates to:
  /// **'في المسجد'**
  String get atMosque;

  /// No description provided for @calendarTitle.
  ///
  /// In ar, this message translates to:
  /// **'تقويم الفجر'**
  String get calendarTitle;

  /// No description provided for @last8Weeks.
  ///
  /// In ar, this message translates to:
  /// **'الفجر في المسجد — آخر 8 أسابيع'**
  String get last8Weeks;

  /// No description provided for @editDay.
  ///
  /// In ar, this message translates to:
  /// **'تعديل يوم {date}'**
  String editDay(Object date);

  /// No description provided for @editsLeft.
  ///
  /// In ar, this message translates to:
  /// **'متبقٍ {n} تعديل هذا الأسبوع'**
  String editsLeft(Object n);

  /// No description provided for @noEditsLeft.
  ///
  /// In ar, this message translates to:
  /// **'استنفدت تعديلات هذا الأسبوع (2 أسبوعيًا).'**
  String get noEditsLeft;

  /// No description provided for @editOnlyRecent.
  ///
  /// In ar, this message translates to:
  /// **'يمكن تعديل آخر 7 أيام فقط.'**
  String get editOnlyRecent;

  /// No description provided for @rankLabel.
  ///
  /// In ar, this message translates to:
  /// **'رتبتك'**
  String get rankLabel;

  /// No description provided for @noRankYet.
  ///
  /// In ar, this message translates to:
  /// **'أول 3 أيام في المسجد تمنحك أول رتبة'**
  String get noRankYet;

  /// No description provided for @nextRankIn.
  ///
  /// In ar, this message translates to:
  /// **'{n} يوم لرتبة «{rank}»'**
  String nextRankIn(Object n, Object rank);

  /// No description provided for @legendMosque.
  ///
  /// In ar, this message translates to:
  /// **'مسجد'**
  String get legendMosque;

  /// No description provided for @legendHome.
  ///
  /// In ar, this message translates to:
  /// **'بيت'**
  String get legendHome;

  /// No description provided for @legendLate.
  ///
  /// In ar, this message translates to:
  /// **'متأخرة'**
  String get legendLate;

  /// No description provided for @emptyStats.
  ///
  /// In ar, this message translates to:
  /// **'صفحتك بيضاء تنتظر أول فجر… ابدأ غدًا بإذن الله'**
  String get emptyStats;

  /// No description provided for @rankBeginner.
  ///
  /// In ar, this message translates to:
  /// **'مبتدئ الفجر'**
  String get rankBeginner;

  /// No description provided for @rankGuardian.
  ///
  /// In ar, this message translates to:
  /// **'حارس الفجر'**
  String get rankGuardian;

  /// No description provided for @rankKnight.
  ///
  /// In ar, this message translates to:
  /// **'فارس الفجر'**
  String get rankKnight;

  /// No description provided for @rankMan.
  ///
  /// In ar, this message translates to:
  /// **'رجل فجر'**
  String get rankMan;

  /// No description provided for @rankFalcon.
  ///
  /// In ar, this message translates to:
  /// **'صقر الفجر'**
  String get rankFalcon;

  /// No description provided for @rankSultan.
  ///
  /// In ar, this message translates to:
  /// **'سلطان الفجر'**
  String get rankSultan;

  /// No description provided for @achFirstT.
  ///
  /// In ar, this message translates to:
  /// **'البداية'**
  String get achFirstT;

  /// No description provided for @achFirstD.
  ///
  /// In ar, this message translates to:
  /// **'أول تسجيل لصلاة الفجر'**
  String get achFirstD;

  /// No description provided for @achWeekT.
  ///
  /// In ar, this message translates to:
  /// **'أسبوع كامل'**
  String get achWeekT;

  /// No description provided for @achWeekD.
  ///
  /// In ar, this message translates to:
  /// **'7 أيام متتالية في المسجد'**
  String get achWeekD;

  /// No description provided for @achFortyT.
  ///
  /// In ar, this message translates to:
  /// **'أربعون يومًا'**
  String get achFortyT;

  /// No description provided for @achFortyD.
  ///
  /// In ar, this message translates to:
  /// **'40 يومًا متتالية في المسجد'**
  String get achFortyD;

  /// No description provided for @achEarlyT.
  ///
  /// In ar, this message translates to:
  /// **'المبكّر'**
  String get achEarlyT;

  /// No description provided for @achEarlyD.
  ///
  /// In ar, this message translates to:
  /// **'5 أيام سجّلت فيها مبكرًا بعد الأذان'**
  String get achEarlyD;

  /// No description provided for @achComebackT.
  ///
  /// In ar, this message translates to:
  /// **'العودة'**
  String get achComebackT;

  /// No description provided for @achComebackD.
  ///
  /// In ar, this message translates to:
  /// **'عدت بعد انقطاع وثبتّ 3 أيام'**
  String get achComebackD;

  /// No description provided for @achUnlocked.
  ///
  /// In ar, this message translates to:
  /// **'مفتوح'**
  String get achUnlocked;

  /// No description provided for @achLocked.
  ///
  /// In ar, this message translates to:
  /// **'مقفل'**
  String get achLocked;

  /// No description provided for @shareTitle.
  ///
  /// In ar, this message translates to:
  /// **'بطاقة المشاركة'**
  String get shareTitle;

  /// No description provided for @shareJoin.
  ///
  /// In ar, this message translates to:
  /// **'انضم لحملة رجال الفجر'**
  String get shareJoin;

  /// No description provided for @shareStreak.
  ///
  /// In ar, this message translates to:
  /// **'{n} يوم فجر في المسجد'**
  String shareStreak(Object n);

  /// No description provided for @shareNameHint.
  ///
  /// In ar, this message translates to:
  /// **'اسمك على البطاقة (اختياري)'**
  String get shareNameHint;

  /// No description provided for @shareButton.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة البطاقة'**
  String get shareButton;

  /// No description provided for @shareText.
  ///
  /// In ar, this message translates to:
  /// **'انضم لحملة رجال الفجر 🌙'**
  String get shareText;

  /// No description provided for @settingsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get settingsTitle;

  /// No description provided for @language.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get language;

  /// No description provided for @arabic.
  ///
  /// In ar, this message translates to:
  /// **'العربية'**
  String get arabic;

  /// No description provided for @english.
  ///
  /// In ar, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @theme.
  ///
  /// In ar, this message translates to:
  /// **'المظهر'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In ar, this message translates to:
  /// **'تلقائي'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In ar, this message translates to:
  /// **'فاتح'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In ar, this message translates to:
  /// **'داكن'**
  String get themeDark;

  /// No description provided for @themeSepia.
  ///
  /// In ar, this message translates to:
  /// **'ورقي'**
  String get themeSepia;

  /// No description provided for @prayerSettings.
  ///
  /// In ar, this message translates to:
  /// **'حساب المواقيت'**
  String get prayerSettings;

  /// No description provided for @calcMethod.
  ///
  /// In ar, this message translates to:
  /// **'طريقة الحساب'**
  String get calcMethod;

  /// No description provided for @methodName.
  ///
  /// In ar, this message translates to:
  /// **'{m, select, egyptian{الهيئة المصرية العامة للمساحة} ummAlQura{أم القرى} muslimWorldLeague{رابطة العالم الإسلامي} isna{أمريكا الشمالية ISNA} karachi{جامعة العلوم الإسلامية بكراتشي} other{}}'**
  String methodName(String m);

  /// No description provided for @asrMadhab.
  ///
  /// In ar, this message translates to:
  /// **'حساب العصر'**
  String get asrMadhab;

  /// No description provided for @asrStandard.
  ///
  /// In ar, this message translates to:
  /// **'الجمهور (شافعي/مالكي/حنبلي)'**
  String get asrStandard;

  /// No description provided for @asrHanafi.
  ///
  /// In ar, this message translates to:
  /// **'حنفي'**
  String get asrHanafi;

  /// No description provided for @adjustments.
  ///
  /// In ar, this message translates to:
  /// **'تعديل يدوي للمواقيت (± 10 دقائق)'**
  String get adjustments;

  /// No description provided for @location.
  ///
  /// In ar, this message translates to:
  /// **'الموقع'**
  String get location;

  /// No description provided for @mosqueSection.
  ///
  /// In ar, this message translates to:
  /// **'مسجدي والتحقق'**
  String get mosqueSection;

  /// No description provided for @proximityCheck.
  ///
  /// In ar, this message translates to:
  /// **'التحقق من القرب عند التسجيل'**
  String get proximityCheck;

  /// No description provided for @proximityDesc.
  ///
  /// In ar, this message translates to:
  /// **'يجب أن تكون على بعد 200 متر من مسجدك. يُحسب على جهازك ولا يُحفظ موقعك.'**
  String get proximityDesc;

  /// No description provided for @clearMosque.
  ///
  /// In ar, this message translates to:
  /// **'حذف المسجد'**
  String get clearMosque;

  /// No description provided for @noMosque.
  ///
  /// In ar, this message translates to:
  /// **'لم يُحفظ مسجد'**
  String get noMosque;

  /// No description provided for @adhkarReminder.
  ///
  /// In ar, this message translates to:
  /// **'تذكير أذكار بعد الصلاة'**
  String get adhkarReminder;

  /// No description provided for @adhkarReminderDesc.
  ///
  /// In ar, this message translates to:
  /// **'إشعار بعد كل صلاة بنصف ساعة'**
  String get adhkarReminderDesc;

  /// No description provided for @displayName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم على بطاقة المشاركة'**
  String get displayName;

  /// No description provided for @about.
  ///
  /// In ar, this message translates to:
  /// **'حول التطبيق'**
  String get about;

  /// No description provided for @privacy.
  ///
  /// In ar, this message translates to:
  /// **'الخصوصية'**
  String get privacy;

  /// No description provided for @privacyBody.
  ///
  /// In ar, this message translates to:
  /// **'لا حسابات ولا جمع لبيانات شخصية. موقعك وتقدمك محفوظان على جهازك فقط، ويُحذفان بحذف التطبيق. تعرض الإعلانات عبر Google AdMob التي قد تجمع معرّف الإعلانات وبيانات استخدام وفق سياسة Google وموافقتك.'**
  String get privacyBody;

  /// No description provided for @licenses.
  ///
  /// In ar, this message translates to:
  /// **'تراخيص المكتبات والخطوط'**
  String get licenses;

  /// No description provided for @resetData.
  ///
  /// In ar, this message translates to:
  /// **'مسح كل البيانات'**
  String get resetData;

  /// No description provided for @resetConfirm.
  ///
  /// In ar, this message translates to:
  /// **'سيتم حذف تقدمك وإعداداتك من هذا الجهاز نهائيًا. هل أنت متأكد؟'**
  String get resetConfirm;

  /// No description provided for @disclaimer.
  ///
  /// In ar, this message translates to:
  /// **'«رجال الفجر» مبادرة تطوعية مستقلة لدعم حملة رجال الفجر، وليس تطبيقًا رسميًا لأي جهة. المواقيت محسوبة فلكيًا وقد تختلف دقائق عن مسجدك؛ اتبع أذان مسجدك المحلي. النصوص الشرعية منقولة من مصادرها مع ذكر المصدر.'**
  String get disclaimer;

  /// No description provided for @version.
  ///
  /// In ar, this message translates to:
  /// **'الإصدار {v}'**
  String version(Object v);

  /// No description provided for @alarmsAndReminders.
  ///
  /// In ar, this message translates to:
  /// **'المنبهات والتذكيرات'**
  String get alarmsAndReminders;

  /// No description provided for @general.
  ///
  /// In ar, this message translates to:
  /// **'عام'**
  String get general;

  /// No description provided for @quranSettings.
  ///
  /// In ar, this message translates to:
  /// **'القرآن'**
  String get quranSettings;

  /// No description provided for @challengeSettings.
  ///
  /// In ar, this message translates to:
  /// **'التحدي'**
  String get challengeSettings;

  /// No description provided for @fontsCredit.
  ///
  /// In ar, this message translates to:
  /// **'الخطوط: Cairo و Amiri Quran برخصة SIL Open Font License 1.1.'**
  String get fontsCredit;

  /// No description provided for @compassCalibrate.
  ///
  /// In ar, this message translates to:
  /// **'حرّك الهاتف على شكل رقم 8 لمعايرة البوصلة، وابتعد عن المعادن والمغناطيس.'**
  String get compassCalibrate;

  /// No description provided for @compassLowAccuracy.
  ///
  /// In ar, this message translates to:
  /// **'دقة البوصلة منخفضة'**
  String get compassLowAccuracy;

  /// No description provided for @compassUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد بوصلة في هذا الجهاز'**
  String get compassUnavailable;

  /// No description provided for @qiblaAligned.
  ///
  /// In ar, this message translates to:
  /// **'أنت تتجه نحو القبلة'**
  String get qiblaAligned;

  /// No description provided for @qiblaBearing.
  ///
  /// In ar, this message translates to:
  /// **'اتجاه القبلة {deg}° من الشمال'**
  String qiblaBearing(Object deg);

  /// No description provided for @myPrayersTitle.
  ///
  /// In ar, this message translates to:
  /// **'صلواتي اليوم'**
  String get myPrayersTitle;

  /// No description provided for @myPrayersAll.
  ///
  /// In ar, this message translates to:
  /// **'ما شاء الله! أتممت فروضك الخمسة اليوم، تقبّل الله منك'**
  String get myPrayersAll;

  /// No description provided for @myPrayersSome.
  ///
  /// In ar, this message translates to:
  /// **'{n} من 5 — أكمل يومك بالصلاة'**
  String myPrayersSome(Object n);

  /// No description provided for @myPrayersNone.
  ///
  /// In ar, this message translates to:
  /// **'كل صلاةٍ موعدٌ مع الله، فلا تفوّت موعدك'**
  String get myPrayersNone;

  /// No description provided for @markDone.
  ///
  /// In ar, this message translates to:
  /// **'صلّيت'**
  String get markDone;

  /// No description provided for @markMissed.
  ///
  /// In ar, this message translates to:
  /// **'فاتتني'**
  String get markMissed;

  /// No description provided for @missedComfort.
  ///
  /// In ar, this message translates to:
  /// **'لا تحزن، باب الله لا يُغلق، والصلاة القادمة فرصة جديدة'**
  String get missedComfort;

  /// No description provided for @prayedThanks.
  ///
  /// In ar, this message translates to:
  /// **'تقبّل الله منك'**
  String get prayedThanks;

  /// No description provided for @notYetTime.
  ///
  /// In ar, this message translates to:
  /// **'لم يحن وقتها بعد'**
  String get notYetTime;

  /// No description provided for @listenAyah.
  ///
  /// In ar, this message translates to:
  /// **'استمع'**
  String get listenAyah;

  /// No description provided for @statusMissed.
  ///
  /// In ar, this message translates to:
  /// **'فاتتني'**
  String get statusMissed;

  /// No description provided for @stopDua.
  ///
  /// In ar, this message translates to:
  /// **'رتّب دعاء الاستيقاظ'**
  String get stopDua;

  /// No description provided for @duaChallengeHint.
  ///
  /// In ar, this message translates to:
  /// **'اضغط على جمل الدعاء بالترتيب لتتأكد أنك استيقظت'**
  String get duaChallengeHint;

  /// No description provided for @soundLab.
  ///
  /// In ar, this message translates to:
  /// **'معمل الأصوات (مؤقت للتجربة)'**
  String get soundLab;

  /// No description provided for @soundLabDesc.
  ///
  /// In ar, this message translates to:
  /// **'جرّب كل صوت على حدة قبل النشر'**
  String get soundLabDesc;

  /// No description provided for @ayahVoice.
  ///
  /// In ar, this message translates to:
  /// **'آية الصلاة — صوت الطفل {n}'**
  String ayahVoice(Object n);

  /// No description provided for @play.
  ///
  /// In ar, this message translates to:
  /// **'تشغيل'**
  String get play;

  /// No description provided for @stop.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف'**
  String get stop;

  /// No description provided for @splashTagline.
  ///
  /// In ar, this message translates to:
  /// **'استيقظ للفجر… وامشِ إلى النور'**
  String get splashTagline;

  /// No description provided for @reciter.
  ///
  /// In ar, this message translates to:
  /// **'القارئ'**
  String get reciter;

  /// No description provided for @reciterName.
  ///
  /// In ar, this message translates to:
  /// **'{id, select, husary{محمود خليل الحصري} minshawy{محمد صديق المنشاوي} alafasy{مشاري راشد العفاسي} abdulbasit{عبد الباسط عبد الصمد} other{}}'**
  String reciterName(String id);

  /// No description provided for @reciting.
  ///
  /// In ar, this message translates to:
  /// **'تلاوة {ayah}'**
  String reciting(Object ayah);

  /// No description provided for @recitationLoading.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ تحميل التلاوة…'**
  String get recitationLoading;

  /// No description provided for @recitationError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تشغيل التلاوة. تحتاج اتصالًا بالإنترنت.'**
  String get recitationError;

  /// No description provided for @quranGestures.
  ///
  /// In ar, this message translates to:
  /// **'اضغط مرتين على الآية لسماعها، واضغط مطولًا لتفسيرها'**
  String get quranGestures;

  /// No description provided for @recitationSource.
  ///
  /// In ar, this message translates to:
  /// **'التلاوات تُشغَّل أونلاين من everyayah.com'**
  String get recitationSource;

  /// No description provided for @empty.
  ///
  /// In ar, this message translates to:
  /// **'لا شيء هنا بعد'**
  String get empty;

  /// No description provided for @supportTitle.
  ///
  /// In ar, this message translates to:
  /// **'ادعم التطبيق'**
  String get supportTitle;

  /// No description provided for @supportBody.
  ///
  /// In ar, this message translates to:
  /// **'شاهد إعلانًا قصيرًا لإخفاء الإعلانات 24 ساعة'**
  String get supportBody;

  /// No description provided for @supportButton.
  ///
  /// In ar, this message translates to:
  /// **'شاهد'**
  String get supportButton;

  /// No description provided for @supportThanks.
  ///
  /// In ar, this message translates to:
  /// **'جزاك الله خيرًا! بلا إعلانات لمدة 24 ساعة'**
  String get supportThanks;

  /// No description provided for @supportUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد إعلان متاح الآن، جرّب لاحقًا'**
  String get supportUnavailable;

  /// No description provided for @adFreeActive.
  ///
  /// In ar, this message translates to:
  /// **'بلا إعلانات حتى {time} — شكرًا لدعمك'**
  String adFreeActive(Object time);

  /// No description provided for @privacyAdChoices.
  ///
  /// In ar, this message translates to:
  /// **'الخصوصية واختيارات الإعلانات'**
  String get privacyAdChoices;

  /// No description provided for @privacyAdChoicesDesc.
  ///
  /// In ar, this message translates to:
  /// **'تعديل موافقتك على الإعلانات'**
  String get privacyAdChoicesDesc;

  /// No description provided for @adhanBy.
  ///
  /// In ar, this message translates to:
  /// **'أذان {name}'**
  String adhanBy(Object name);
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
      <String>['ar', 'en'].contains(locale.languageCode);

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
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
