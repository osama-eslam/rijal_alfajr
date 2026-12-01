// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'رجال الفجر';

  @override
  String get ok => 'حسنًا';

  @override
  String get cancel => 'إلغاء';

  @override
  String get save => 'حفظ';

  @override
  String get close => 'إغلاق';

  @override
  String get done => 'تم';

  @override
  String get next => 'التالي';

  @override
  String get back => 'رجوع';

  @override
  String get skip => 'تخطٍّ';

  @override
  String get start => 'ابدأ';

  @override
  String get edit => 'تعديل';

  @override
  String get delete => 'حذف';

  @override
  String get share => 'مشاركة';

  @override
  String get copy => 'نسخ';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get enable => 'تفعيل';

  @override
  String get loading => 'جارٍ التحميل…';

  @override
  String get errorGeneric => 'حدث خطأ غير متوقع، حاول مرة أخرى.';

  @override
  String minutesShort(Object n) {
    return '$n د';
  }

  @override
  String minutesBefore(Object n) {
    return '$n دقيقة قبل الأذان';
  }

  @override
  String get atAdhan => 'عند الأذان';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navQuran => 'القرآن';

  @override
  String get navAdhkar => 'الأذكار';

  @override
  String get navAlarms => 'المنبهات';

  @override
  String get navStats => 'الإحصاءات';

  @override
  String get prayerFajr => 'الفجر';

  @override
  String get prayerSunrise => 'الشروق';

  @override
  String get prayerDhuhr => 'الظهر';

  @override
  String get prayerAsr => 'العصر';

  @override
  String get prayerMaghrib => 'المغرب';

  @override
  String get prayerIsha => 'العشاء';

  @override
  String get greetingNight => 'ليلة هانئة… والفجر قريب';

  @override
  String get greetingMorning => 'صباح النور والبركة';

  @override
  String get greetingEvening => 'مساء الطمأنينة';

  @override
  String get nextPrayer => 'الصلاة القادمة';

  @override
  String nextPrayerIn(Object name) {
    return '$name بعد';
  }

  @override
  String get todayPrayers => 'صلوات اليوم';

  @override
  String get fajrCheckin => 'سجّل صلاة الفجر';

  @override
  String get checkinTitle => 'أين أدّيت صلاة الفجر اليوم؟';

  @override
  String get checkinAtMosque => 'في المسجد';

  @override
  String get checkinAtMosqueDesc => 'تُحتسب في سلسلة المسجد';

  @override
  String get checkinAtHome => 'في البيت';

  @override
  String get checkinAtHomeDesc => 'تُحتسب صلاة، لا تدخل سلسلة المسجد';

  @override
  String get checkinNotYet => 'لم يؤذَّن للفجر بعد. التسجيل يبدأ من الأذان.';

  @override
  String get checkinLateNote =>
      'مرّ وقت الشروق: ستُسجَّل متأخرة ولا تدخل سلسلة المسجد. المهم أنك صليت، والغد فرصة جديدة.';

  @override
  String get checkedInMosque => 'صلّيت الفجر في بيت الله اليوم، هنيئًا لك';

  @override
  String get checkedInHome => 'صلّيت الفجر اليوم، تقبّل الله منك';

  @override
  String get checkedInLate => 'سُجّلت صلاة الفجر متأخرة';

  @override
  String streakDays(Object n) {
    return '$n يوم';
  }

  @override
  String get currentStreak => 'السلسلة الحالية';

  @override
  String get longestStreak => 'أطول سلسلة';

  @override
  String get quickActions => 'اختصارات';

  @override
  String get nearestMosque => 'أقرب مسجد';

  @override
  String get continueReading => 'أكمل القراءة';

  @override
  String get wirdProgress => 'ورد الختمة';

  @override
  String get qibla => 'القبلة';

  @override
  String get challenge => 'التحدي';

  @override
  String get achievements => 'الإنجازات';

  @override
  String get shareCard => 'بطاقة مشاركة';

  @override
  String get dailyMessageTitle => 'نورٌ لقلبك اليوم';

  @override
  String get hijriSuffix => 'هـ';

  @override
  String get celebrateTitle => 'تقبّل الله منك';

  @override
  String get celebrateBody => 'خطوةٌ جديدة في طريق النور مع رجال الفجر';

  @override
  String tooFar(String m) {
    return 'يبدو أنك على بعد $m متر من مسجدك. سجّل وأنت في المسجد، أو اختر «في البيت».';
  }

  @override
  String get locationUnavailable => 'تعذّر تحديد موقعك الآن للتحقق من القرب.';

  @override
  String get noLocationBanner => 'حدّد مدينتك لمواقيت دقيقة';

  @override
  String get setLocation => 'تحديد الموقع';

  @override
  String markPrayer(Object name) {
    return 'صلاة $name';
  }

  @override
  String get statusOnTime => 'في وقتها';

  @override
  String get statusLate => 'متأخرة';

  @override
  String get statusNone => 'لم تُسجَّل';

  @override
  String get inCongregation => 'في جماعة';

  @override
  String hijriMonth(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      '1': 'محرم',
      '2': 'صفر',
      '3': 'ربيع الأول',
      '4': 'ربيع الآخر',
      '5': 'جمادى الأولى',
      '6': 'جمادى الآخرة',
      '7': 'رجب',
      '8': 'شعبان',
      '9': 'رمضان',
      '10': 'شوال',
      '11': 'ذو القعدة',
      '12': 'ذو الحجة',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get obWelcomeTitle => 'أهلًا بك في رجال الفجر';

  @override
  String get obWelcomeBody =>
      'رفيقك كل يوم لتستيقظ للفجر، وتمشي إلى المسجد، وتثبت مع إخوانك في حملة «رجال الفجر». أذان بأصوات قريبة من قلبك، ومواقيت دقيقة بلا إنترنت، وأذكار، ومصحف كامل.';

  @override
  String get obLocationTitle => 'موقعك لحساب المواقيت';

  @override
  String get obLocationBody =>
      'نحسب المواقيت على جهازك فقط. لا نرسل موقعك لأي جهة.';

  @override
  String get useGps => 'استخدم موقعي الحالي';

  @override
  String get chooseCity => 'اختر مدينة يدويًا';

  @override
  String get obPermsTitle => 'أذونات المنبه';

  @override
  String get obPermsBody =>
      'لكي يرن المنبه في موعده حتى والهاتف مقفل، نحتاج بعض الأذونات. يمكنك تغييرها لاحقًا.';

  @override
  String get permNotifications => 'الإشعارات';

  @override
  String get permNotificationsDesc => 'لإظهار المنبه والتذكيرات';

  @override
  String get permExact => 'المنبهات الدقيقة';

  @override
  String get permExactDesc => 'ليرن المنبه في الدقيقة المحددة تمامًا';

  @override
  String get permBattery => 'استثناء توفير البطارية';

  @override
  String get permBatteryDesc => 'حتى لا يوقف النظام المنبه أثناء النوم';

  @override
  String get permAtt => 'الإعلانات المخصّصة';

  @override
  String get permAttDesc => 'اختياري: يساعد على دعم التطبيق مجانًا';

  @override
  String get grant => 'سماح';

  @override
  String get granted => 'تم';

  @override
  String get obAlarmsTitle => 'اختر منبهاتك';

  @override
  String get obAlarmsBody => 'حدّد متى تريد الاستيقاظ قبل الأذان.';

  @override
  String get myMosque => 'مسجدي';

  @override
  String get myMosqueDesc =>
      'اختياري: احفظ موقع مسجدك للتحقق من القرب عند التسجيل (يتم على جهازك فقط).';

  @override
  String get setMosqueHere => 'أنا في المسجد الآن، احفظه';

  @override
  String get mosqueSaved => 'تم حفظ مسجدك';

  @override
  String get finish => 'لنبدأ';

  @override
  String get locationDenied =>
      'لم يُسمح بالوصول إلى الموقع. اختر مدينتك يدويًا.';

  @override
  String get locationServiceOff =>
      'خدمة الموقع مغلقة. فعّلها أو اختر مدينتك يدويًا.';

  @override
  String get exactAlarmExplainTitle => 'لماذا المنبهات الدقيقة؟';

  @override
  String get exactAlarmExplainBody =>
      'أندرويد يؤخر المنبهات العادية لتوفير البطارية. هذا الإذن يضمن أن يرن منبه الفجر في وقته بالضبط. ستُفتح صفحة الإعدادات: فعّل «السماح بضبط المنبهات والتذكيرات».';

  @override
  String get cityPickerTitle => 'اختر مدينتك';

  @override
  String get searchCity => 'ابحث عن محافظة';

  @override
  String get customCity => 'مدينة أو إحداثيات مخصصة';

  @override
  String get cityName => 'اسم المكان';

  @override
  String get latitude => 'خط العرض';

  @override
  String get longitude => 'خط الطول';

  @override
  String get invalidCoords => 'إحداثيات غير صحيحة';

  @override
  String get alarmsTitle => 'المنبهات';

  @override
  String alarmFor(Object name) {
    return 'منبه $name';
  }

  @override
  String get minutesBeforeAdhan => 'قبل الأذان بـ';

  @override
  String get sound => 'النغمة';

  @override
  String soundName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'adhan_random': 'الأذان — صوت مختلف كل مرة',
      'adhan1': 'الأذان — الصوت الأول',
      'adhan2': 'الأذان — الصوت الثاني',
      'adhan3': 'الأذان — الصوت الثالث',
      'dawn': 'فجر هادئ',
      'breeze': 'نسيم',
      'chime': 'أجراس',
      'other': 'نغمة',
    });
    return '$_temp0';
  }

  @override
  String get vibrate => 'اهتزاز';

  @override
  String get snooze => 'غفوة';

  @override
  String get snoozeDesc => '5 دقائق، مرتين بحد أقصى';

  @override
  String get remindersTitle => 'تذكيرات بالإشعار';

  @override
  String get dhuhrReminder => 'تذكير الظهر';

  @override
  String get ishaReminder => 'تذكير العشاء';

  @override
  String get reminderDesc => 'إشعار عند الأذان (بدون منبه)';

  @override
  String get upcomingAlarms => 'المنبهات القادمة';

  @override
  String get noUpcoming => 'لا توجد منبهات مفعّلة. فعّل منبه الفجر بالأعلى.';

  @override
  String get testAlarm => 'تجربة المنبه بعد 10 ثوانٍ';

  @override
  String get testAlarmScheduled =>
      'سيرن المنبه بعد 10 ثوانٍ. يمكنك قفل الشاشة للتجربة.';

  @override
  String get alarmNotRinging => 'المنبه لا يرن؟';

  @override
  String get stopChallengeTitle => 'تحدي الإيقاف (ضد النوم مرة أخرى)';

  @override
  String get stopNone => 'بدون';

  @override
  String get stopHold => 'اضغط مطولًا 3 ثوانٍ';

  @override
  String get stopMath => 'حل مسألة جمع';

  @override
  String nextScheduledAt(Object date, Object time) {
    return '$date · $time';
  }

  @override
  String get diagTitle => 'المنبه لا يرن؟';

  @override
  String get diagIntro =>
      'افحص هذه النقاط بالترتيب. كل نقطة حمراء لها زر يفتح الإعداد الصحيح.';

  @override
  String get diagNotifications => 'الإشعارات مسموحة';

  @override
  String get diagExact => 'المنبهات الدقيقة مسموحة';

  @override
  String get diagBattery => 'التطبيق مستثنى من توفير البطارية';

  @override
  String get diagDnd => 'وضع «عدم الإزعاج» مغلق';

  @override
  String get diagDndNote =>
      'المنبه يرن عادة حتى مع «عدم الإزعاج»، لكن بعض الأجهزة تكتمه.';

  @override
  String get diagFullScreen => 'السماح بالشاشة الكاملة فوق القفل';

  @override
  String get diagFix => 'إصلاح';

  @override
  String get diagOk => 'سليم';

  @override
  String get diagOemNote =>
      'بعض الشركات (شاومي، أوبو، هواوي، سامسونج…) تغلق التطبيقات في الخلفية. فعّل «التشغيل التلقائي» للتطبيق من إعدادات الهاتف، ولا تغلقه من قائمة التطبيقات الحديثة.';

  @override
  String get diagIosNote =>
      'على آيفون لا يمكن لأي تطبيق (بدون صلاحيات خاصة من Apple) أن يرن كمنبه حقيقي إذا كان الهاتف على الوضع الصامت أو أُغلق التطبيق. لذلك نرسل 5 إشعارات متتالية بفاصل دقيقة بصوت واضح. اجعل الإشعارات «حساسة للوقت» مفعّلة، وأبقِ الرنين مفتوحًا، ولا تغلق التطبيق من مبدّل التطبيقات ليلًا.';

  @override
  String get openSettings => 'فتح الإعدادات';

  @override
  String alarmRingTitle(Object name) {
    return 'حان وقت الاستيقاظ لصلاة $name';
  }

  @override
  String adhanAt(Object time) {
    return 'الأذان $time';
  }

  @override
  String get stopAlarm => 'إيقاف';

  @override
  String get holdToStop => 'اضغط مطولًا للإيقاف';

  @override
  String solveToStop(Object a, Object b) {
    return '$a + $b = ؟';
  }

  @override
  String get wrongAnswer => 'حاول مرة أخرى';

  @override
  String snoozeBtn(Object left) {
    return 'غفوة 5 دقائق ($left)';
  }

  @override
  String get testAlarmTitle => 'تجربة المنبه';

  @override
  String get alarmStopped => 'صباح النور. توضّأ وامشِ إلى بيت الله بسكينة';

  @override
  String get channelReminders => 'تذكيرات الصلاة';

  @override
  String get channelAdhkar => 'أذكار بعد الصلاة';

  @override
  String get channelWird => 'تذكير الورد';

  @override
  String alarmNotifTitle(Object name) {
    return 'منبه $name';
  }

  @override
  String alarmNotifBody(Object time) {
    return 'الأذان الساعة $time';
  }

  @override
  String reminderNotifTitle(Object name) {
    return 'حان وقت صلاة $name';
  }

  @override
  String adhkarNotifTitle(Object name) {
    return 'أذكار بعد صلاة $name';
  }

  @override
  String get adhkarNotifBody => 'دقيقتان مع أذكار ما بعد الصلاة';

  @override
  String get killTitle => 'قد لا يرن المنبه';

  @override
  String get killBody => 'أُغلق التطبيق. افتحه مرة أخرى ليعمل المنبه.';

  @override
  String get wirdNotifTitle => 'وردك اليوم';

  @override
  String get wirdNotifBody => 'صفحات قليلة تقربك من ختم القرآن';

  @override
  String get adhkarTitle => 'الأذكار';

  @override
  String get afterPrayer => 'أذكار بعد الصلاة';

  @override
  String afterPrayerFor(Object name) {
    return 'أذكار بعد $name';
  }

  @override
  String get morningAdhkar => 'أذكار الصباح';

  @override
  String get eveningAdhkar => 'أذكار المساء';

  @override
  String get freeTasbih => 'المسبحة';

  @override
  String get tapToCount => 'اضغط للعدّ';

  @override
  String countOf(Object c, Object t) {
    return '$c / $t';
  }

  @override
  String get adhkarDone => 'أتممت أذكارك، جعلها الله نورًا لك';

  @override
  String get reset => 'تصفير';

  @override
  String get nextDhikr => 'التالي';

  @override
  String times(Object n) {
    return '× $n';
  }

  @override
  String get adhkarSourceNote =>
      'النصوص من «حصن المسلم» والمصادر المذكورة تحت كل ذكر.';

  @override
  String get choosePrayer => 'اختر الصلاة';

  @override
  String get sabahMasaHint =>
      'بعد الفجر: أذكار الصباح · بعد المغرب (أو العصر): أذكار المساء';

  @override
  String get quranTitle => 'القرآن الكريم';

  @override
  String get tabSurahs => 'السور';

  @override
  String get tabJuz => 'الأجزاء';

  @override
  String get tabHizb => 'الأحزاب';

  @override
  String get tabPages => 'الصفحات';

  @override
  String get searchQuran => 'البحث في القرآن';

  @override
  String get searchSurahHint => 'اسم السورة أو رقمها';

  @override
  String surahInfo(Object type, Object count) {
    return '$type · $count آية';
  }

  @override
  String get meccan => 'مكية';

  @override
  String get medinan => 'مدنية';

  @override
  String juzN(Object n) {
    return 'الجزء $n';
  }

  @override
  String hizbN(Object n) {
    return 'الحزب $n';
  }

  @override
  String pageN(Object n) {
    return 'صفحة $n';
  }

  @override
  String continueReadingAt(Object surah, Object ayah) {
    return '$surah · آية $ayah';
  }

  @override
  String get noLastRead => 'ابدأ القراءة من الفاتحة';

  @override
  String get bookmarks => 'العلامات';

  @override
  String get noBookmarks =>
      'لا توجد علامات بعد. اضغط مطولًا على أي آية لإضافة علامة.';

  @override
  String get addBookmark => 'إضافة علامة';

  @override
  String get bookmarkNote => 'ملاحظة (اختياري)';

  @override
  String get bookmarkAdded => 'تمت إضافة العلامة';

  @override
  String get copyAyah => 'نسخ الآية';

  @override
  String get copied => 'تم النسخ';

  @override
  String get shareAyah => 'مشاركة كبطاقة';

  @override
  String get showTafsir => 'التفسير الميسر';

  @override
  String get showTranslation => 'الترجمة الإنجليزية';

  @override
  String get translationName => 'Sahih International';

  @override
  String get fontSize => 'حجم الخط';

  @override
  String get keepScreenOn => 'إبقاء الشاشة مضاءة أثناء القراءة';

  @override
  String get readerOptions => 'خيارات القراءة';

  @override
  String searchResults(Object n) {
    return '$n نتيجة';
  }

  @override
  String get searchEmpty => 'لا توجد نتائج';

  @override
  String get searchHint => 'اكتب كلمة من آية (بدون تشكيل)';

  @override
  String ayahRef(Object surah, Object ayah) {
    return '$surah : $ayah';
  }

  @override
  String get aboutQuranText =>
      'نص القرآن الكريم (الرسم العثماني) وبيانات السور والأجزاء والصفحات والترجمة والتفسير من مشروع تنزيل Tanzil.net، مستخدمة دون أي تعديل، بموجب رخصة المشاع الإبداعي (نسب المصنف 3.0). يرجى زيارة tanzil.net لمتابعة التحديثات.';

  @override
  String get sourcesTitle => 'المصادر والتراخيص';

  @override
  String get wirdTitle => 'ورد الختمة';

  @override
  String get wirdCreate => 'ابدأ ختمة جديدة';

  @override
  String wirdDays(Object n) {
    return '$n يوم';
  }

  @override
  String get customDays => 'مدة مخصصة';

  @override
  String get wirdToday => 'ورد اليوم';

  @override
  String wirdPortion(Object from, Object to) {
    return 'من صفحة $from إلى $to';
  }

  @override
  String get wirdMarkDone => 'أتممت ورد اليوم';

  @override
  String get wirdDoneToday => 'أتممت ورد اليوم، بارك الله فيك';

  @override
  String get wirdReminder => 'تذكير يومي';

  @override
  String get wirdCompleted => 'ما شاء الله! أتممت الختمة. تقبّل الله منك.';

  @override
  String get wirdReset => 'إنهاء الخطة';

  @override
  String wirdPagesPerDay(Object n, Object juz) {
    return '$n صفحة يوميًا (≈ $juz جزء)';
  }

  @override
  String get wirdNone => 'لا توجد خطة ختمة بعد';

  @override
  String get wirdRead => 'اقرأ الآن';

  @override
  String wirdDayOf(Object d, Object t) {
    return 'اليوم $d من $t';
  }

  @override
  String get wirdCaughtUp => 'أنت على الموعد';

  @override
  String wirdBehind(Object n) {
    return 'متأخر $n يوم — لا بأس، أكمل بهدوء';
  }

  @override
  String wirdJuzRange(Object n) {
    return 'يبدأ في الجزء $n';
  }

  @override
  String get challengeTitle => 'تحدي الفجر';

  @override
  String get challengeCampaign => 'حملة رجال الفجر';

  @override
  String challengeProgress(Object done, Object total) {
    return '$done من $total يوم';
  }

  @override
  String get challengeLength => 'مدة التحدي';

  @override
  String get challengeStart => 'تاريخ البدء';

  @override
  String get challengeEncourage =>
      'كل فجرٍ تشهده في المسجد خطوة نحو الهدف. استمر، فالله يرى سعيك';

  @override
  String get challengeDone => 'أتممت التحدي! ثبتك الله.';

  @override
  String challengeDaysLeft(Object n) {
    return 'متبقٍ $n يوم';
  }

  @override
  String get statsTitle => 'الإحصاءات';

  @override
  String get adherence => 'الالتزام';

  @override
  String get week => 'أسبوع';

  @override
  String get month => 'شهر';

  @override
  String get allTime => 'الكل';

  @override
  String get fajrPrayed => 'صلاة الفجر';

  @override
  String get atMosque => 'في المسجد';

  @override
  String get calendarTitle => 'تقويم الفجر';

  @override
  String get last8Weeks => 'الفجر في المسجد — آخر 8 أسابيع';

  @override
  String editDay(Object date) {
    return 'تعديل يوم $date';
  }

  @override
  String editsLeft(Object n) {
    return 'متبقٍ $n تعديل هذا الأسبوع';
  }

  @override
  String get noEditsLeft => 'استنفدت تعديلات هذا الأسبوع (2 أسبوعيًا).';

  @override
  String get editOnlyRecent => 'يمكن تعديل آخر 7 أيام فقط.';

  @override
  String get rankLabel => 'رتبتك';

  @override
  String get noRankYet => 'أول 3 أيام في المسجد تمنحك أول رتبة';

  @override
  String nextRankIn(Object n, Object rank) {
    return '$n يوم لرتبة «$rank»';
  }

  @override
  String get legendMosque => 'مسجد';

  @override
  String get legendHome => 'بيت';

  @override
  String get legendLate => 'متأخرة';

  @override
  String get emptyStats => 'صفحتك بيضاء تنتظر أول فجر… ابدأ غدًا بإذن الله';

  @override
  String get rankBeginner => 'مبتدئ الفجر';

  @override
  String get rankGuardian => 'حارس الفجر';

  @override
  String get rankKnight => 'فارس الفجر';

  @override
  String get rankMan => 'رجل فجر';

  @override
  String get rankFalcon => 'صقر الفجر';

  @override
  String get rankSultan => 'سلطان الفجر';

  @override
  String get achFirstT => 'البداية';

  @override
  String get achFirstD => 'أول تسجيل لصلاة الفجر';

  @override
  String get achWeekT => 'أسبوع كامل';

  @override
  String get achWeekD => '7 أيام متتالية في المسجد';

  @override
  String get achFortyT => 'أربعون يومًا';

  @override
  String get achFortyD => '40 يومًا متتالية في المسجد';

  @override
  String get achEarlyT => 'المبكّر';

  @override
  String get achEarlyD => '5 أيام سجّلت فيها مبكرًا بعد الأذان';

  @override
  String get achComebackT => 'العودة';

  @override
  String get achComebackD => 'عدت بعد انقطاع وثبتّ 3 أيام';

  @override
  String get achUnlocked => 'مفتوح';

  @override
  String get achLocked => 'مقفل';

  @override
  String get shareTitle => 'بطاقة المشاركة';

  @override
  String get shareJoin => 'انضم لحملة رجال الفجر';

  @override
  String shareStreak(Object n) {
    return '$n يوم فجر في المسجد';
  }

  @override
  String get shareNameHint => 'اسمك على البطاقة (اختياري)';

  @override
  String get shareButton => 'مشاركة البطاقة';

  @override
  String get shareText => 'انضم لحملة رجال الفجر 🌙';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get language => 'اللغة';

  @override
  String get arabic => 'العربية';

  @override
  String get english => 'English';

  @override
  String get theme => 'المظهر';

  @override
  String get themeSystem => 'تلقائي';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get themeSepia => 'ورقي';

  @override
  String get prayerSettings => 'حساب المواقيت';

  @override
  String get calcMethod => 'طريقة الحساب';

  @override
  String methodName(String m) {
    String _temp0 = intl.Intl.selectLogic(m, {
      'egyptian': 'الهيئة المصرية العامة للمساحة',
      'ummAlQura': 'أم القرى',
      'muslimWorldLeague': 'رابطة العالم الإسلامي',
      'isna': 'أمريكا الشمالية ISNA',
      'karachi': 'جامعة العلوم الإسلامية بكراتشي',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get asrMadhab => 'حساب العصر';

  @override
  String get asrStandard => 'الجمهور (شافعي/مالكي/حنبلي)';

  @override
  String get asrHanafi => 'حنفي';

  @override
  String get adjustments => 'تعديل يدوي للمواقيت (± 10 دقائق)';

  @override
  String get location => 'الموقع';

  @override
  String get mosqueSection => 'مسجدي والتحقق';

  @override
  String get proximityCheck => 'التحقق من القرب عند التسجيل';

  @override
  String get proximityDesc =>
      'يجب أن تكون على بعد 200 متر من مسجدك. يُحسب على جهازك ولا يُحفظ موقعك.';

  @override
  String get clearMosque => 'حذف المسجد';

  @override
  String get noMosque => 'لم يُحفظ مسجد';

  @override
  String get adhkarReminder => 'تذكير أذكار بعد الصلاة';

  @override
  String get adhkarReminderDesc => 'إشعار بعد كل صلاة بنصف ساعة';

  @override
  String get displayName => 'الاسم على بطاقة المشاركة';

  @override
  String get about => 'حول التطبيق';

  @override
  String get privacy => 'الخصوصية';

  @override
  String get privacyBody =>
      'لا حسابات ولا جمع لبيانات شخصية. موقعك وتقدمك محفوظان على جهازك فقط، ويُحذفان بحذف التطبيق. تعرض الإعلانات عبر Google AdMob التي قد تجمع معرّف الإعلانات وبيانات استخدام وفق سياسة Google وموافقتك.';

  @override
  String get licenses => 'تراخيص المكتبات والخطوط';

  @override
  String get resetData => 'مسح كل البيانات';

  @override
  String get resetConfirm =>
      'سيتم حذف تقدمك وإعداداتك من هذا الجهاز نهائيًا. هل أنت متأكد؟';

  @override
  String get disclaimer =>
      '«رجال الفجر» مبادرة تطوعية مستقلة لدعم حملة رجال الفجر، وليس تطبيقًا رسميًا لأي جهة. المواقيت محسوبة فلكيًا وقد تختلف دقائق عن مسجدك؛ اتبع أذان مسجدك المحلي. النصوص الشرعية منقولة من مصادرها مع ذكر المصدر.';

  @override
  String version(Object v) {
    return 'الإصدار $v';
  }

  @override
  String get alarmsAndReminders => 'المنبهات والتذكيرات';

  @override
  String get general => 'عام';

  @override
  String get quranSettings => 'القرآن';

  @override
  String get challengeSettings => 'التحدي';

  @override
  String get fontsCredit =>
      'الخطوط: Cairo و Amiri Quran برخصة SIL Open Font License 1.1.';

  @override
  String get compassCalibrate =>
      'حرّك الهاتف على شكل رقم 8 لمعايرة البوصلة، وابتعد عن المعادن والمغناطيس.';

  @override
  String get compassLowAccuracy => 'دقة البوصلة منخفضة';

  @override
  String get compassUnavailable => 'لا توجد بوصلة في هذا الجهاز';

  @override
  String get qiblaAligned => 'أنت تتجه نحو القبلة';

  @override
  String qiblaBearing(Object deg) {
    return 'اتجاه القبلة $deg° من الشمال';
  }

  @override
  String get myPrayersTitle => 'صلواتي اليوم';

  @override
  String get myPrayersAll =>
      'ما شاء الله! أتممت فروضك الخمسة اليوم، تقبّل الله منك';

  @override
  String myPrayersSome(Object n) {
    return '$n من 5 — أكمل يومك بالصلاة';
  }

  @override
  String get myPrayersNone => 'كل صلاةٍ موعدٌ مع الله، فلا تفوّت موعدك';

  @override
  String get markDone => 'صلّيت';

  @override
  String get markMissed => 'فاتتني';

  @override
  String get missedComfort =>
      'لا تحزن، باب الله لا يُغلق، والصلاة القادمة فرصة جديدة';

  @override
  String get prayedThanks => 'تقبّل الله منك';

  @override
  String get notYetTime => 'لم يحن وقتها بعد';

  @override
  String get listenAyah => 'استمع';

  @override
  String get statusMissed => 'فاتتني';

  @override
  String get stopDua => 'رتّب دعاء الاستيقاظ';

  @override
  String get duaChallengeHint =>
      'اضغط على جمل الدعاء بالترتيب لتتأكد أنك استيقظت';

  @override
  String get soundLab => 'معمل الأصوات (مؤقت للتجربة)';

  @override
  String get soundLabDesc => 'جرّب كل صوت على حدة قبل النشر';

  @override
  String ayahVoice(Object n) {
    return 'آية الصلاة — صوت الطفل $n';
  }

  @override
  String get play => 'تشغيل';

  @override
  String get stop => 'إيقاف';

  @override
  String get splashTagline => 'استيقظ للفجر… وامشِ إلى النور';

  @override
  String get reciter => 'القارئ';

  @override
  String reciterName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'husary': 'محمود خليل الحصري',
      'minshawy': 'محمد صديق المنشاوي',
      'alafasy': 'مشاري راشد العفاسي',
      'abdulbasit': 'عبد الباسط عبد الصمد',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String reciting(Object ayah) {
    return 'تلاوة $ayah';
  }

  @override
  String get recitationLoading => 'جارٍ تحميل التلاوة…';

  @override
  String get recitationError => 'تعذّر تشغيل التلاوة. تحتاج اتصالًا بالإنترنت.';

  @override
  String get quranGestures =>
      'اضغط مرتين على الآية لسماعها، واضغط مطولًا لتفسيرها';

  @override
  String get recitationSource => 'التلاوات تُشغَّل أونلاين من everyayah.com';

  @override
  String get empty => 'لا شيء هنا بعد';

  @override
  String get supportTitle => 'ادعم التطبيق';

  @override
  String get supportBody => 'شاهد إعلانًا قصيرًا لإخفاء الإعلانات 24 ساعة';

  @override
  String get supportButton => 'شاهد';

  @override
  String get supportThanks => 'جزاك الله خيرًا! بلا إعلانات لمدة 24 ساعة';

  @override
  String get supportUnavailable => 'لا يوجد إعلان متاح الآن، جرّب لاحقًا';

  @override
  String adFreeActive(Object time) {
    return 'بلا إعلانات حتى $time — شكرًا لدعمك';
  }

  @override
  String get privacyAdChoices => 'الخصوصية واختيارات الإعلانات';

  @override
  String get privacyAdChoicesDesc => 'تعديل موافقتك على الإعلانات';

  @override
  String adhanBy(Object name) {
    return 'أذان $name';
  }
}
