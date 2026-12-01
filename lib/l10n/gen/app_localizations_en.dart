// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Rijal Al-Fajr';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get close => 'Close';

  @override
  String get done => 'Done';

  @override
  String get next => 'Next';

  @override
  String get back => 'Back';

  @override
  String get skip => 'Skip';

  @override
  String get start => 'Start';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get share => 'Share';

  @override
  String get copy => 'Copy';

  @override
  String get retry => 'Retry';

  @override
  String get enable => 'Enable';

  @override
  String get loading => 'Loading…';

  @override
  String get errorGeneric => 'Something went wrong, please try again.';

  @override
  String minutesShort(Object n) {
    return '$n min';
  }

  @override
  String minutesBefore(Object n) {
    return '$n min before adhan';
  }

  @override
  String get atAdhan => 'At adhan';

  @override
  String get navHome => 'Home';

  @override
  String get navQuran => 'Quran';

  @override
  String get navAdhkar => 'Adhkar';

  @override
  String get navAlarms => 'Alarms';

  @override
  String get navStats => 'Stats';

  @override
  String get prayerFajr => 'Fajr';

  @override
  String get prayerSunrise => 'Sunrise';

  @override
  String get prayerDhuhr => 'Dhuhr';

  @override
  String get prayerAsr => 'Asr';

  @override
  String get prayerMaghrib => 'Maghrib';

  @override
  String get prayerIsha => 'Isha';

  @override
  String get greetingNight => 'A peaceful night… Fajr is near';

  @override
  String get greetingMorning => 'A morning of light and blessing';

  @override
  String get greetingEvening => 'An evening of tranquility';

  @override
  String get nextPrayer => 'Next prayer';

  @override
  String nextPrayerIn(Object name) {
    return '$name in';
  }

  @override
  String get todayPrayers => 'Today\'s prayers';

  @override
  String get fajrCheckin => 'Check in Fajr';

  @override
  String get checkinTitle => 'Where did you pray Fajr today?';

  @override
  String get checkinAtMosque => 'At the mosque';

  @override
  String get checkinAtMosqueDesc => 'Counts for your mosque streak';

  @override
  String get checkinAtHome => 'At home';

  @override
  String get checkinAtHomeDesc => 'Counts as prayed, not for the mosque streak';

  @override
  String get checkinNotYet =>
      'Fajr adhan has not been called yet. Check-in opens at adhan.';

  @override
  String get checkinLateNote =>
      'Sunrise has passed: this will be saved as late and won\'t count for the mosque streak. What matters is you prayed — tomorrow is a new chance.';

  @override
  String get checkedInMosque =>
      'You prayed Fajr in the house of Allah today — congratulations';

  @override
  String get checkedInHome => 'You prayed Fajr today — may Allah accept it';

  @override
  String get checkedInLate => 'Fajr logged as late';

  @override
  String streakDays(Object n) {
    return '$n days';
  }

  @override
  String get currentStreak => 'Current streak';

  @override
  String get longestStreak => 'Longest streak';

  @override
  String get quickActions => 'Quick actions';

  @override
  String get nearestMosque => 'Nearest mosque';

  @override
  String get continueReading => 'Continue reading';

  @override
  String get wirdProgress => 'Khatma wird';

  @override
  String get qibla => 'Qibla';

  @override
  String get challenge => 'Challenge';

  @override
  String get achievements => 'Achievements';

  @override
  String get shareCard => 'Share card';

  @override
  String get dailyMessageTitle => 'Light for your heart today';

  @override
  String get hijriSuffix => 'AH';

  @override
  String get celebrateTitle => 'May Allah accept it from you';

  @override
  String get celebrateBody =>
      'One more step on the path of light with the Men of Fajr';

  @override
  String tooFar(String m) {
    return 'You seem to be $m m away from your mosque. Check in at the mosque, or choose \"At home\".';
  }

  @override
  String get locationUnavailable =>
      'Could not get your location to verify proximity.';

  @override
  String get noLocationBanner => 'Set your city for accurate times';

  @override
  String get setLocation => 'Set location';

  @override
  String markPrayer(Object name) {
    return '$name prayer';
  }

  @override
  String get statusOnTime => 'On time';

  @override
  String get statusLate => 'Late';

  @override
  String get statusNone => 'Not logged';

  @override
  String get inCongregation => 'In congregation';

  @override
  String hijriMonth(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      '1': 'Muharram',
      '2': 'Safar',
      '3': 'Rabi al-Awwal',
      '4': 'Rabi al-Akhir',
      '5': 'Jumada al-Ula',
      '6': 'Jumada al-Akhirah',
      '7': 'Rajab',
      '8': 'Shaban',
      '9': 'Ramadan',
      '10': 'Shawwal',
      '11': 'Dhu al-Qadah',
      '12': 'Dhu al-Hijjah',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get obWelcomeTitle => 'Welcome to Rijal Al-Fajr';

  @override
  String get obWelcomeBody =>
      'Your daily companion to wake for Fajr, walk to the mosque and stay steadfast with the \"Rijal Al-Fajr\" campaign. Adhan in voices close to your heart, offline prayer times, adhkar and a full Quran.';

  @override
  String get obLocationTitle => 'Your location for prayer times';

  @override
  String get obLocationBody =>
      'Times are calculated on your device only. Your location is never sent anywhere.';

  @override
  String get useGps => 'Use my current location';

  @override
  String get chooseCity => 'Choose a city manually';

  @override
  String get obPermsTitle => 'Alarm permissions';

  @override
  String get obPermsBody =>
      'For alarms to ring on time even when the phone is locked we need a few permissions. You can change them later.';

  @override
  String get permNotifications => 'Notifications';

  @override
  String get permNotificationsDesc => 'To show alarms and reminders';

  @override
  String get permExact => 'Exact alarms';

  @override
  String get permExactDesc => 'So the alarm rings at the exact minute';

  @override
  String get permBattery => 'Battery optimization exemption';

  @override
  String get permBatteryDesc =>
      'So the system does not stop alarms while you sleep';

  @override
  String get permAtt => 'Personalized ads';

  @override
  String get permAttDesc => 'Optional: helps keep the app free';

  @override
  String get grant => 'Allow';

  @override
  String get granted => 'Granted';

  @override
  String get obAlarmsTitle => 'Choose your alarms';

  @override
  String get obAlarmsBody => 'Pick how long before the adhan you want to wake.';

  @override
  String get myMosque => 'My mosque';

  @override
  String get myMosqueDesc =>
      'Optional: save your mosque to verify proximity at check-in (done on-device only).';

  @override
  String get setMosqueHere => 'I\'m at the mosque now, save it';

  @override
  String get mosqueSaved => 'Mosque saved';

  @override
  String get finish => 'Let\'s begin';

  @override
  String get locationDenied =>
      'Location access denied. Please choose your city manually.';

  @override
  String get locationServiceOff =>
      'Location services are off. Turn them on or choose your city.';

  @override
  String get exactAlarmExplainTitle => 'Why exact alarms?';

  @override
  String get exactAlarmExplainBody =>
      'Android may delay regular alarms to save battery. This permission makes sure your Fajr alarm rings exactly on time. The settings page will open: enable \"Allow setting alarms and reminders\".';

  @override
  String get cityPickerTitle => 'Choose your city';

  @override
  String get searchCity => 'Search governorate';

  @override
  String get customCity => 'Custom city / coordinates';

  @override
  String get cityName => 'Place name';

  @override
  String get latitude => 'Latitude';

  @override
  String get longitude => 'Longitude';

  @override
  String get invalidCoords => 'Invalid coordinates';

  @override
  String get alarmsTitle => 'Alarms';

  @override
  String alarmFor(Object name) {
    return '$name alarm';
  }

  @override
  String get minutesBeforeAdhan => 'Before adhan';

  @override
  String get sound => 'Sound';

  @override
  String soundName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'adhan_random': 'Adhan — a different voice each time',
      'adhan1': 'Adhan — voice 1',
      'adhan2': 'Adhan — voice 2',
      'adhan3': 'Adhan — voice 3',
      'dawn': 'Gentle dawn',
      'breeze': 'Breeze',
      'chime': 'Chimes',
      'other': 'Tone',
    });
    return '$_temp0';
  }

  @override
  String get vibrate => 'Vibrate';

  @override
  String get snooze => 'Snooze';

  @override
  String get snoozeDesc => '5 minutes, at most twice';

  @override
  String get remindersTitle => 'Notification reminders';

  @override
  String get dhuhrReminder => 'Dhuhr reminder';

  @override
  String get ishaReminder => 'Isha reminder';

  @override
  String get reminderDesc => 'A notification at adhan (no alarm)';

  @override
  String get upcomingAlarms => 'Upcoming alarms';

  @override
  String get noUpcoming => 'No alarms enabled. Turn on the Fajr alarm above.';

  @override
  String get testAlarm => 'Test alarm in 10 seconds';

  @override
  String get testAlarmScheduled =>
      'The alarm will ring in 10 seconds. You can lock the screen to test.';

  @override
  String get alarmNotRinging => 'Alarm not ringing?';

  @override
  String get stopChallengeTitle => 'Stop challenge (anti-oversleep)';

  @override
  String get stopNone => 'None';

  @override
  String get stopHold => 'Hold for 3 seconds';

  @override
  String get stopMath => 'Solve an addition';

  @override
  String nextScheduledAt(Object date, Object time) {
    return '$date · $time';
  }

  @override
  String get diagTitle => 'Alarm not ringing?';

  @override
  String get diagIntro =>
      'Check these items in order. Each red item has a button that opens the right setting.';

  @override
  String get diagNotifications => 'Notifications allowed';

  @override
  String get diagExact => 'Exact alarms allowed';

  @override
  String get diagBattery => 'App excluded from battery optimization';

  @override
  String get diagDnd => 'Do Not Disturb is off';

  @override
  String get diagDndNote =>
      'Alarms usually ring through DND, but some devices silence them.';

  @override
  String get diagFullScreen => 'Full-screen over lock screen allowed';

  @override
  String get diagFix => 'Fix';

  @override
  String get diagOk => 'OK';

  @override
  String get diagOemNote =>
      'Some brands (Xiaomi, Oppo, Huawei, Samsung…) kill background apps. Enable \"Autostart\" for this app and avoid swiping it away from recent apps.';

  @override
  String get diagIosNote =>
      'On iPhone no app (without special Apple entitlements) can ring a true alarm when the phone is on silent or the app was closed. So we send 5 notifications one minute apart with a clear sound. Keep Time-Sensitive notifications on, the ringer on, and avoid force-closing the app at night.';

  @override
  String get openSettings => 'Open settings';

  @override
  String alarmRingTitle(Object name) {
    return 'Time to wake up for $name';
  }

  @override
  String adhanAt(Object time) {
    return 'Adhan at $time';
  }

  @override
  String get stopAlarm => 'Stop';

  @override
  String get holdToStop => 'Hold to stop';

  @override
  String solveToStop(Object a, Object b) {
    return '$a + $b = ?';
  }

  @override
  String get wrongAnswer => 'Try again';

  @override
  String snoozeBtn(Object left) {
    return 'Snooze 5 min ($left)';
  }

  @override
  String get testAlarmTitle => 'Test alarm';

  @override
  String get alarmStopped =>
      'Good morning. Make wudu and walk to the mosque calmly';

  @override
  String get channelReminders => 'Prayer reminders';

  @override
  String get channelAdhkar => 'Post-prayer adhkar';

  @override
  String get channelWird => 'Wird reminder';

  @override
  String alarmNotifTitle(Object name) {
    return '$name alarm';
  }

  @override
  String alarmNotifBody(Object time) {
    return 'Adhan at $time';
  }

  @override
  String reminderNotifTitle(Object name) {
    return 'It\'s time for $name';
  }

  @override
  String adhkarNotifTitle(Object name) {
    return 'Adhkar after $name';
  }

  @override
  String get adhkarNotifBody => 'Two minutes of post-prayer adhkar';

  @override
  String get killTitle => 'Your alarm may not ring';

  @override
  String get killBody => 'The app was closed. Reopen it so the alarm can ring.';

  @override
  String get wirdNotifTitle => 'Today\'s wird';

  @override
  String get wirdNotifBody => 'A few pages closer to completing the Quran';

  @override
  String get adhkarTitle => 'Adhkar';

  @override
  String get afterPrayer => 'After-prayer adhkar';

  @override
  String afterPrayerFor(Object name) {
    return 'Adhkar after $name';
  }

  @override
  String get morningAdhkar => 'Morning adhkar';

  @override
  String get eveningAdhkar => 'Evening adhkar';

  @override
  String get freeTasbih => 'Tasbih counter';

  @override
  String get tapToCount => 'Tap to count';

  @override
  String countOf(Object c, Object t) {
    return '$c / $t';
  }

  @override
  String get adhkarDone =>
      'Adhkar complete — may Allah make them a light for you';

  @override
  String get reset => 'Reset';

  @override
  String get nextDhikr => 'Next';

  @override
  String times(Object n) {
    return '× $n';
  }

  @override
  String get adhkarSourceNote =>
      'Texts from \"Hisn al-Muslim\" and the sources listed under each item.';

  @override
  String get choosePrayer => 'Choose the prayer';

  @override
  String get sabahMasaHint =>
      'After Fajr: morning adhkar · After Maghrib (or Asr): evening adhkar';

  @override
  String get quranTitle => 'The Holy Quran';

  @override
  String get tabSurahs => 'Surahs';

  @override
  String get tabJuz => 'Juz';

  @override
  String get tabHizb => 'Hizb';

  @override
  String get tabPages => 'Pages';

  @override
  String get searchQuran => 'Search the Quran';

  @override
  String get searchSurahHint => 'Surah name or number';

  @override
  String surahInfo(Object type, Object count) {
    return '$type · $count ayahs';
  }

  @override
  String get meccan => 'Meccan';

  @override
  String get medinan => 'Medinan';

  @override
  String juzN(Object n) {
    return 'Juz $n';
  }

  @override
  String hizbN(Object n) {
    return 'Hizb $n';
  }

  @override
  String pageN(Object n) {
    return 'Page $n';
  }

  @override
  String continueReadingAt(Object surah, Object ayah) {
    return '$surah · ayah $ayah';
  }

  @override
  String get noLastRead => 'Start reading from Al-Fatiha';

  @override
  String get bookmarks => 'Bookmarks';

  @override
  String get noBookmarks => 'No bookmarks yet. Long-press any ayah to add one.';

  @override
  String get addBookmark => 'Add bookmark';

  @override
  String get bookmarkNote => 'Note (optional)';

  @override
  String get bookmarkAdded => 'Bookmark added';

  @override
  String get copyAyah => 'Copy ayah';

  @override
  String get copied => 'Copied';

  @override
  String get shareAyah => 'Share as card';

  @override
  String get showTafsir => 'Tafsir (Al-Muyassar)';

  @override
  String get showTranslation => 'English translation';

  @override
  String get translationName => 'Sahih International';

  @override
  String get fontSize => 'Font size';

  @override
  String get keepScreenOn => 'Keep screen on while reading';

  @override
  String get readerOptions => 'Reading options';

  @override
  String searchResults(Object n) {
    return '$n results';
  }

  @override
  String get searchEmpty => 'No results';

  @override
  String get searchHint =>
      'Type a word from an ayah (Arabic, no diacritics needed)';

  @override
  String ayahRef(Object surah, Object ayah) {
    return '$surah : $ayah';
  }

  @override
  String get aboutQuranText =>
      'The Quran text (Uthmani script), surah/juz/page metadata, translation and tafsir are from the Tanzil Project (tanzil.net), used verbatim under the Creative Commons Attribution 3.0 licence. Please visit tanzil.net to track updates.';

  @override
  String get sourcesTitle => 'Sources & licences';

  @override
  String get wirdTitle => 'Khatma planner';

  @override
  String get wirdCreate => 'Start a new khatma';

  @override
  String wirdDays(Object n) {
    return '$n days';
  }

  @override
  String get customDays => 'Custom';

  @override
  String get wirdToday => 'Today\'s portion';

  @override
  String wirdPortion(Object from, Object to) {
    return 'Pages $from to $to';
  }

  @override
  String get wirdMarkDone => 'I finished today\'s portion';

  @override
  String get wirdDoneToday => 'Today\'s portion done, barakallahu feek';

  @override
  String get wirdReminder => 'Daily reminder';

  @override
  String get wirdCompleted =>
      'MashaAllah! You completed the khatma. May Allah accept it.';

  @override
  String get wirdReset => 'End plan';

  @override
  String wirdPagesPerDay(Object n, Object juz) {
    return '$n pages a day (≈ $juz juz)';
  }

  @override
  String get wirdNone => 'No khatma plan yet';

  @override
  String get wirdRead => 'Read now';

  @override
  String wirdDayOf(Object d, Object t) {
    return 'Day $d of $t';
  }

  @override
  String get wirdCaughtUp => 'You are on track';

  @override
  String wirdBehind(Object n) {
    return '$n days behind — no worries, keep going';
  }

  @override
  String wirdJuzRange(Object n) {
    return 'Starts in juz $n';
  }

  @override
  String get challengeTitle => 'Fajr challenge';

  @override
  String get challengeCampaign => 'Rijal Al-Fajr campaign';

  @override
  String challengeProgress(Object done, Object total) {
    return '$done of $total days';
  }

  @override
  String get challengeLength => 'Challenge length';

  @override
  String get challengeStart => 'Start date';

  @override
  String get challengeEncourage =>
      'Every Fajr at the mosque is a step closer. Keep going — Allah sees your effort';

  @override
  String get challengeDone =>
      'Challenge complete! May Allah keep you steadfast.';

  @override
  String challengeDaysLeft(Object n) {
    return '$n days left';
  }

  @override
  String get statsTitle => 'Statistics';

  @override
  String get adherence => 'Adherence';

  @override
  String get week => 'Week';

  @override
  String get month => 'Month';

  @override
  String get allTime => 'All';

  @override
  String get fajrPrayed => 'Fajr prayed';

  @override
  String get atMosque => 'At mosque';

  @override
  String get calendarTitle => 'Fajr calendar';

  @override
  String get last8Weeks => 'Fajr at mosque — last 8 weeks';

  @override
  String editDay(Object date) {
    return 'Edit $date';
  }

  @override
  String editsLeft(Object n) {
    return '$n edits left this week';
  }

  @override
  String get noEditsLeft => 'No edits left this week (2 per week).';

  @override
  String get editOnlyRecent => 'Only the last 7 days can be edited.';

  @override
  String get rankLabel => 'Your rank';

  @override
  String get noRankYet =>
      'Your first 3 days at the mosque earn your first rank';

  @override
  String nextRankIn(Object n, Object rank) {
    return '$n days to \"$rank\"';
  }

  @override
  String get legendMosque => 'Mosque';

  @override
  String get legendHome => 'Home';

  @override
  String get legendLate => 'Late';

  @override
  String get emptyStats =>
      'Your page is waiting for its first Fajr… start tomorrow, in shaa Allah';

  @override
  String get rankBeginner => 'Fajr Beginner';

  @override
  String get rankGuardian => 'Fajr Guardian';

  @override
  String get rankKnight => 'Fajr Knight';

  @override
  String get rankMan => 'Fajr Man';

  @override
  String get rankFalcon => 'Fajr Falcon';

  @override
  String get rankSultan => 'Fajr Sultan';

  @override
  String get achFirstT => 'First step';

  @override
  String get achFirstD => 'Your first Fajr check-in';

  @override
  String get achWeekT => 'Full week';

  @override
  String get achWeekD => '7 days in a row at the mosque';

  @override
  String get achFortyT => 'Forty days';

  @override
  String get achFortyD => '40 days in a row at the mosque';

  @override
  String get achEarlyT => 'Early riser';

  @override
  String get achEarlyD => '5 days checked in early after adhan';

  @override
  String get achComebackT => 'Comeback';

  @override
  String get achComebackD => 'Came back after a break and held 3 days';

  @override
  String get achUnlocked => 'Unlocked';

  @override
  String get achLocked => 'Locked';

  @override
  String get shareTitle => 'Share card';

  @override
  String get shareJoin => 'Join the Rijal Al-Fajr campaign';

  @override
  String shareStreak(Object n) {
    return '$n days of Fajr at the mosque';
  }

  @override
  String get shareNameHint => 'Your name on the card (optional)';

  @override
  String get shareButton => 'Share card';

  @override
  String get shareText => 'Join the Rijal Al-Fajr campaign 🌙';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get arabic => 'العربية';

  @override
  String get english => 'English';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSepia => 'Sepia';

  @override
  String get prayerSettings => 'Prayer time calculation';

  @override
  String get calcMethod => 'Calculation method';

  @override
  String methodName(String m) {
    String _temp0 = intl.Intl.selectLogic(m, {
      'egyptian': 'Egyptian General Authority of Survey',
      'ummAlQura': 'Umm Al-Qura',
      'muslimWorldLeague': 'Muslim World League',
      'isna': 'ISNA (North America)',
      'karachi': 'Karachi (Univ. of Islamic Sciences)',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get asrMadhab => 'Asr calculation';

  @override
  String get asrStandard => 'Standard (Shafi/Maliki/Hanbali)';

  @override
  String get asrHanafi => 'Hanafi';

  @override
  String get adjustments => 'Manual adjustments (± 10 min)';

  @override
  String get location => 'Location';

  @override
  String get mosqueSection => 'My mosque & verification';

  @override
  String get proximityCheck => 'Verify proximity at check-in';

  @override
  String get proximityDesc =>
      'You must be within 200 m of your mosque. Computed on-device; your location is not stored.';

  @override
  String get clearMosque => 'Remove mosque';

  @override
  String get noMosque => 'No mosque saved';

  @override
  String get adhkarReminder => 'Post-prayer adhkar reminder';

  @override
  String get adhkarReminderDesc =>
      'A notification 30 minutes after each prayer';

  @override
  String get displayName => 'Name on share card';

  @override
  String get about => 'About';

  @override
  String get privacy => 'Privacy';

  @override
  String get privacyBody =>
      'No accounts and no personal data collection. Your location and progress stay on your device and are deleted when you uninstall. Ads are served by Google AdMob, which may collect the advertising ID and usage data per Google\'s policy and your consent.';

  @override
  String get licenses => 'Open-source licences';

  @override
  String get resetData => 'Erase all data';

  @override
  String get resetConfirm =>
      'Your progress and settings will be permanently erased from this device. Are you sure?';

  @override
  String get disclaimer =>
      '\"Rijal Al-Fajr\" is an independent volunteer initiative supporting the Rijal Al-Fajr campaign; it is not an official app of any organization. Times are astronomically calculated and may differ by minutes from your mosque; follow your local mosque\'s adhan. Religious texts are quoted with their sources.';

  @override
  String version(Object v) {
    return 'Version $v';
  }

  @override
  String get alarmsAndReminders => 'Alarms & reminders';

  @override
  String get general => 'General';

  @override
  String get quranSettings => 'Quran';

  @override
  String get challengeSettings => 'Challenge';

  @override
  String get fontsCredit =>
      'Fonts: Cairo and Amiri Quran under the SIL Open Font License 1.1.';

  @override
  String get compassCalibrate =>
      'Move your phone in a figure-8 to calibrate, away from metal and magnets.';

  @override
  String get compassLowAccuracy => 'Low compass accuracy';

  @override
  String get compassUnavailable => 'This device has no compass';

  @override
  String get qiblaAligned => 'You are facing the Qibla';

  @override
  String qiblaBearing(Object deg) {
    return 'Qibla is $deg° from north';
  }

  @override
  String get myPrayersTitle => 'My prayers today';

  @override
  String get myPrayersAll =>
      'MashaAllah! All five prayers today — may Allah accept them';

  @override
  String myPrayersSome(Object n) {
    return '$n of 5 — complete your day with prayer';
  }

  @override
  String get myPrayersNone =>
      'Every prayer is a meeting with Allah — don\'t miss it';

  @override
  String get markDone => 'Prayed';

  @override
  String get markMissed => 'Missed';

  @override
  String get missedComfort =>
      'Don\'t lose heart — Allah\'s door never closes; the next prayer is a new chance';

  @override
  String get prayedThanks => 'May Allah accept it';

  @override
  String get notYetTime => 'Not time yet';

  @override
  String get listenAyah => 'Listen';

  @override
  String get statusMissed => 'Missed';

  @override
  String get stopDua => 'Order the waking dua';

  @override
  String get duaChallengeHint =>
      'Tap the dua phrases in order to make sure you are awake';

  @override
  String get soundLab => 'Sound lab (temporary, for testing)';

  @override
  String get soundLabDesc => 'Preview every sound before release';

  @override
  String ayahVoice(Object n) {
    return 'Prayer ayah — child voice $n';
  }

  @override
  String get play => 'Play';

  @override
  String get stop => 'Stop';

  @override
  String get splashTagline => 'Wake for Fajr… walk toward the light';

  @override
  String get reciter => 'Reciter';

  @override
  String reciterName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'husary': 'Mahmoud Khalil Al-Husary',
      'minshawy': 'Mohamed Siddiq Al-Minshawi',
      'alafasy': 'Mishary Rashid Alafasy',
      'abdulbasit': 'Abdul Basit Abdul Samad',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String reciting(Object ayah) {
    return 'Reciting $ayah';
  }

  @override
  String get recitationLoading => 'Loading recitation…';

  @override
  String get recitationError =>
      'Could not play the recitation. An internet connection is needed.';

  @override
  String get quranGestures =>
      'Double-tap an ayah to hear it, long-press for its tafsir';

  @override
  String get recitationSource => 'Recitations stream from everyayah.com';

  @override
  String get empty => 'Nothing here yet';

  @override
  String get supportTitle => 'Support the app';

  @override
  String get supportBody => 'Watch a short ad to remove ads for 24 hours';

  @override
  String get supportButton => 'Watch';

  @override
  String get supportThanks => 'Jazak Allahu khayran! Ad-free for 24 hours';

  @override
  String get supportUnavailable => 'No ad available right now, try later';

  @override
  String adFreeActive(Object time) {
    return 'Ad-free until $time — thanks for your support';
  }

  @override
  String get privacyAdChoices => 'Privacy & ad choices';

  @override
  String get privacyAdChoicesDesc => 'Change your ad consent';

  @override
  String adhanBy(Object name) {
    return 'Adhan — $name';
  }
}
