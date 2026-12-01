/// App-wide constants. The bundle/package id lives in ONE config file:
/// `app_identity.xcconfig` (read by Gradle and by Xcode). Keep [AppConstants.appId]
/// in sync with it (used only for display / share links).
class AppConstants {
  AppConstants._();

  static const String appId = 'com.obsidianwolves.rijal_alfajr'; // Android (Play); iOS bundle id has no "_"
  static const String nameAr = 'رجال الفجر';
  static const String nameEn = 'Rijal Al-Fajr';

  /// Campaign dates (edit freely). Used as the default challenge start.
  static final DateTime campaignStart = DateTime(2026, 12, 1);
  static final DateTime campaignEnd = DateTime(2027, 3, 31);

  static const List<int> challengeOptions = [7, 21, 40, 100];
  static const int defaultChallengeDays = 40;

  static const int scheduleDaysAhead = 14;
  static const int iosNotificationBudget = 60; // iOS keeps max 64 pending.
  static const int iosChainLength = 5;
  static const int snoozeMinutes = 5;
  static const int maxSnoozes = 2;
  static const int maxManualEditsPerWeek = 2;
  static const int manualEditWindowDays = 7;
  static const double mosqueRadiusMeters = 200;
  static const int earlyCheckinMinutes = 30;

  static const String supportEmail = 'osamaeldeep113@gmail.com';
  static const String tanzilUrl = 'https://tanzil.net';
  static const String nearestMosqueUrl = 'https://www.google.com/maps/search/?api=1&query=mosque';
}

/// Alarm sounds. Recorded adhans (family voices, processed by
/// tool/process_voices.py) + calm generated tones. To add one: put
/// `<id>.m4a` in assets/audio and `<id>.caf` (<= 30 s) in ios/Runner/Sounds,
/// add ONE line here and a label in the `soundName` ARB select.
class AlarmSound {
  const AlarmSound(this.id, this.asset, {this.adhan = false});
  final String id;
  final String asset;
  final bool adhan;
  String get iosFile => asset.endsWith('.wav') ? asset.split('/').last : '$id.caf';

  /// Special id: a different family adhan voice for each alarm.
  static const String randomAdhanId = 'adhan_random';

  static const List<AlarmSound> all = [
    AlarmSound(randomAdhanId, 'assets/audio/adhan1.m4a', adhan: true),
    AlarmSound('adhan1', 'assets/audio/adhan1.m4a', adhan: true),
    AlarmSound('adhan2', 'assets/audio/adhan2.m4a', adhan: true),
    AlarmSound('adhan3', 'assets/audio/adhan3.m4a', adhan: true),
    AlarmSound('dawn', 'assets/audio/dawn.wav'),
    AlarmSound('breeze', 'assets/audio/breeze.wav'),
    AlarmSound('chime', 'assets/audio/chime.wav'),
  ];

  static List<AlarmSound> get adhans => all.where((s) => s.adhan && s.id != randomAdhanId).toList();

  /// The regular (non-adhan) tone used for the 2nd ring after a snooze: loud, but calm.
  static const AlarmSound snoozeTone = AlarmSound('dawn', 'assets/audio/dawn.wav');

  static AlarmSound byId(String id) =>
      all.firstWhere((s) => s.id == id, orElse: () => all[1]);

  /// Resolves the configured sound for one alarm. "Random adhan" picks a voice
  /// from [seed] (the alarm id) so it differs by day and prayer, yet stays the
  /// same if the schedule is rebuilt.
  static AlarmSound resolve(String id, int seed) {
    if (id != randomAdhanId) return byId(id);
    final list = adhans;
    return list[(seed * 2654435761 >> 7).abs() % list.length];
  }
}

/// Children reciting {إِنَّ ٱلصَّلَوٰةَ كَانَتْ عَلَى ٱلْمُؤْمِنِينَ كِتَٰبًا مَّوْقُوتًا}
/// (An-Nisa 4:103) — used as the Dhuhr/Isha reminder sound and on Home.
class AyahVoice {
  const AyahVoice(this.id);
  final String id; // ayah_kidN
  String get asset => 'assets/audio/$id.m4a';
  String get iosFile => '$id.caf';
  String get androidRaw => id; // res/raw/<id>.ogg

  static const List<AyahVoice> all = [AyahVoice('ayah_kid1'), AyahVoice('ayah_kid2'), AyahVoice('ayah_kid3')];

  /// A different child's voice each time (deterministic per [seed]).
  static AyahVoice pick(int seed) => all[(seed * 2654435761 >> 7).abs() % all.length];

  static AyahVoice random() => all[DateTime.now().microsecondsSinceEpoch % all.length];
}

/// Online per-ayah recitation (everyayah.com). Needs internet; nothing is bundled.
/// Check each reciter's usage terms before release (see STORE_CHECKLIST).
class Reciter {
  const Reciter(this.id, this.folder);
  final String id; // ARB select key in `reciterName`
  final String folder;

  static const List<Reciter> all = [
    Reciter('husary', 'Husary_128kbps'),
    Reciter('minshawy', 'Minshawy_Murattal_128kbps'),
    Reciter('alafasy', 'Alafasy_128kbps'),
    Reciter('abdulbasit', 'Abdul_Basit_Murattal_192kbps'),
  ];

  static Reciter byId(String id) => all.firstWhere((r) => r.id == id, orElse: () => all.first);

  String url(int surah, int ayah) =>
      'https://everyayah.com/data/$folder/${surah.toString().padLeft(3, '0')}${ayah.toString().padLeft(3, '0')}.mp3';
}
