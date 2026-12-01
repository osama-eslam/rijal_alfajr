import '../../core/constants.dart';
import '../../core/theme/app_theme.dart';
import 'prayer.dart';

enum CalcMethodChoice { egyptian, ummAlQura, muslimWorldLeague, isna, karachi }

enum StopChallenge { none, hold, math, dua }

class AlarmConfig {
  const AlarmConfig({
    required this.enabled,
    required this.minutesBefore,
    this.sound = 'adhan_random',
    this.vibrate = true,
    this.snooze = true,
  });

  final bool enabled;
  final int minutesBefore;
  final String sound;
  final bool vibrate;
  final bool snooze;

  AlarmConfig copyWith({bool? enabled, int? minutesBefore, String? sound, bool? vibrate, bool? snooze}) =>
      AlarmConfig(
        enabled: enabled ?? this.enabled,
        minutesBefore: minutesBefore ?? this.minutesBefore,
        sound: sound ?? this.sound,
        vibrate: vibrate ?? this.vibrate,
        snooze: snooze ?? this.snooze,
      );

  Map<String, dynamic> toJson() =>
      {'e': enabled, 'm': minutesBefore, 's': sound, 'v': vibrate, 'z': snooze};

  factory AlarmConfig.fromJson(Map<String, dynamic> j, AlarmConfig def) => AlarmConfig(
        enabled: j['e'] as bool? ?? def.enabled,
        minutesBefore: (j['m'] as num?)?.toInt() ?? def.minutesBefore,
        sound: j['s'] as String? ?? def.sound,
        vibrate: j['v'] as bool? ?? def.vibrate,
        snooze: j['z'] as bool? ?? def.snooze,
      );
}

class SavedPlace {
  const SavedPlace({required this.lat, required this.lng, required this.name, this.fromGps = false});
  final double lat;
  final double lng;
  final String name;
  final bool fromGps;

  Map<String, dynamic> toJson() => {'lat': lat, 'lng': lng, 'n': name, 'g': fromGps};
  static SavedPlace? fromJson(Object? j) {
    if (j is! Map) return null;
    return SavedPlace(
      lat: (j['lat'] as num).toDouble(),
      lng: (j['lng'] as num).toDouble(),
      name: j['n'] as String? ?? '',
      fromGps: j['g'] as bool? ?? false,
    );
  }
}

class AppSettings {
  AppSettings({
    this.localeCode = 'ar',
    this.theme = AppThemeChoice.dark,
    this.method = CalcMethodChoice.egyptian,
    this.hanafiAsr = false,
    Map<Prayer, int>? adjustments,
    this.location,
    Map<Prayer, AlarmConfig>? alarms,
    this.dhuhrReminder = false,
    this.ishaReminder = false,
    this.stopChallenge = StopChallenge.dua,
    this.adhkarReminder = true,
    this.mosque,
    this.proximityCheck = false,
    this.challengeDays = AppConstants.defaultChallengeDays,
    DateTime? challengeStart,
    this.displayName = '',
    this.keepScreenOn = true,
    this.quranFontSize = 26,
    this.showTranslation = false,
    this.showTafsir = false,
    this.reciter = 'husary',
    this.onboardingDone = false,
    DateTime? firstUse,
  })  : adjustments = adjustments ?? {for (final p in Prayer.values) p: 0},
        alarms = alarms ?? defaultAlarms,
        challengeStart = challengeStart ?? AppConstants.campaignStart,
        firstUse = firstUse ?? DateTime.now();

  static final Map<Prayer, AlarmConfig> defaultAlarms = {
    Prayer.fajr: const AlarmConfig(enabled: true, minutesBefore: 30),
    Prayer.asr: const AlarmConfig(enabled: false, minutesBefore: 10),
    Prayer.maghrib: const AlarmConfig(enabled: false, minutesBefore: 5),
  };

  final String localeCode;
  final AppThemeChoice theme;
  final CalcMethodChoice method;
  final bool hanafiAsr;
  final Map<Prayer, int> adjustments;
  final SavedPlace? location;
  final Map<Prayer, AlarmConfig> alarms;
  final bool dhuhrReminder;
  final bool ishaReminder;
  final StopChallenge stopChallenge;
  final bool adhkarReminder;
  final SavedPlace? mosque;
  final bool proximityCheck;
  final int challengeDays;
  final DateTime challengeStart;
  final String displayName;
  final bool keepScreenOn;
  final double quranFontSize;
  final bool showTranslation;
  final bool showTafsir;
  final String reciter;
  final bool onboardingDone;
  final DateTime firstUse;

  AlarmConfig alarmFor(Prayer p) => alarms[p] ?? defaultAlarms[p]!;

  AppSettings copyWith({
    String? localeCode,
    AppThemeChoice? theme,
    CalcMethodChoice? method,
    bool? hanafiAsr,
    Map<Prayer, int>? adjustments,
    SavedPlace? location,
    Map<Prayer, AlarmConfig>? alarms,
    bool? dhuhrReminder,
    bool? ishaReminder,
    StopChallenge? stopChallenge,
    bool? adhkarReminder,
    SavedPlace? mosque,
    bool clearMosque = false,
    bool? proximityCheck,
    int? challengeDays,
    DateTime? challengeStart,
    String? displayName,
    bool? keepScreenOn,
    double? quranFontSize,
    bool? showTranslation,
    bool? showTafsir,
    String? reciter,
    bool? onboardingDone,
  }) =>
      AppSettings(
        localeCode: localeCode ?? this.localeCode,
        theme: theme ?? this.theme,
        method: method ?? this.method,
        hanafiAsr: hanafiAsr ?? this.hanafiAsr,
        adjustments: adjustments ?? this.adjustments,
        location: location ?? this.location,
        alarms: alarms ?? this.alarms,
        dhuhrReminder: dhuhrReminder ?? this.dhuhrReminder,
        ishaReminder: ishaReminder ?? this.ishaReminder,
        stopChallenge: stopChallenge ?? this.stopChallenge,
        adhkarReminder: adhkarReminder ?? this.adhkarReminder,
        mosque: clearMosque ? null : (mosque ?? this.mosque),
        proximityCheck: proximityCheck ?? this.proximityCheck,
        challengeDays: challengeDays ?? this.challengeDays,
        challengeStart: challengeStart ?? this.challengeStart,
        displayName: displayName ?? this.displayName,
        keepScreenOn: keepScreenOn ?? this.keepScreenOn,
        quranFontSize: quranFontSize ?? this.quranFontSize,
        showTranslation: showTranslation ?? this.showTranslation,
        showTafsir: showTafsir ?? this.showTafsir,
        reciter: reciter ?? this.reciter,
        onboardingDone: onboardingDone ?? this.onboardingDone,
        firstUse: firstUse,
      );

  Map<String, dynamic> toJson() => {
        'locale': localeCode,
        'theme': theme.name,
        'method': method.name,
        'hanafi': hanafiAsr,
        'adj': {for (final e in adjustments.entries) e.key.name: e.value},
        'loc': location?.toJson(),
        'alarms': {for (final e in alarms.entries) e.key.name: e.value.toJson()},
        'dhuhrR': dhuhrReminder,
        'ishaR': ishaReminder,
        'stop': stopChallenge.name,
        'adhkarR': adhkarReminder,
        'mosque': mosque?.toJson(),
        'prox': proximityCheck,
        'chDays': challengeDays,
        'chStart': challengeStart.toIso8601String(),
        'name': displayName,
        'screenOn': keepScreenOn,
        'qFont': quranFontSize,
        'trans': showTranslation,
        'tafsir': showTafsir,
        'reciter': reciter,
        'onb': onboardingDone,
        'first': firstUse.toIso8601String(),
      };

  factory AppSettings.fromJson(Map<String, dynamic> j) {
    T byName<T extends Enum>(List<T> values, Object? name, T def) =>
        values.firstWhere((v) => v.name == name, orElse: () => def);
    final adj = <Prayer, int>{for (final p in Prayer.values) p: 0};
    (j['adj'] as Map?)?.forEach((k, v) {
      final p = Prayer.values.where((e) => e.name == k);
      if (p.isNotEmpty) adj[p.first] = (v as num).toInt();
    });
    final alarms = Map<Prayer, AlarmConfig>.from(defaultAlarms);
    (j['alarms'] as Map?)?.forEach((k, v) {
      final p = Prayer.values.where((e) => e.name == k);
      if (p.isNotEmpty && defaultAlarms.containsKey(p.first)) {
        alarms[p.first] = AlarmConfig.fromJson(Map<String, dynamic>.from(v as Map), defaultAlarms[p.first]!);
      }
    });
    return AppSettings(
      localeCode: j['locale'] as String? ?? 'ar',
      theme: byName(AppThemeChoice.values, j['theme'], AppThemeChoice.dark),
      method: byName(CalcMethodChoice.values, j['method'], CalcMethodChoice.egyptian),
      hanafiAsr: j['hanafi'] as bool? ?? false,
      adjustments: adj,
      location: SavedPlace.fromJson(j['loc']),
      alarms: alarms,
      dhuhrReminder: j['dhuhrR'] as bool? ?? false,
      ishaReminder: j['ishaR'] as bool? ?? false,
      stopChallenge: byName(StopChallenge.values, j['stop'], StopChallenge.dua),
      adhkarReminder: j['adhkarR'] as bool? ?? true,
      mosque: SavedPlace.fromJson(j['mosque']),
      proximityCheck: j['prox'] as bool? ?? false,
      challengeDays: (j['chDays'] as num?)?.toInt() ?? AppConstants.defaultChallengeDays,
      challengeStart: DateTime.tryParse(j['chStart'] as String? ?? ''),
      displayName: j['name'] as String? ?? '',
      keepScreenOn: j['screenOn'] as bool? ?? true,
      quranFontSize: (j['qFont'] as num?)?.toDouble() ?? 26,
      showTranslation: j['trans'] as bool? ?? false,
      showTafsir: j['tafsir'] as bool? ?? false,
      reciter: j['reciter'] as String? ?? 'husary',
      onboardingDone: j['onb'] as bool? ?? false,
      firstUse: DateTime.tryParse(j['first'] as String? ?? ''),
    );
  }
}
