/// App-wide constants. The bundle/package id lives in ONE config file:
/// `app_identity.xcconfig` (read by Gradle and by Xcode). Keep [AppConstants.appId]
/// in sync with it (used only for display / share links).
class AppConstants {
  AppConstants._();

  static const String appId = 'com.obsidianwolves.rijalalfajr';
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

  static const String supportEmail = 'PLACEHOLDER_EMAIL';
  static const String tanzilUrl = 'https://tanzil.net';
  static const String nearestMosqueUrl = 'https://www.google.com/maps/search/?api=1&query=mosque';
}

/// Alarm sounds. To add a recorded adhan: drop the file in assets/audio (and a
/// <=30 s clip with the SAME name in ios/Runner/Sounds) and add ONE line here,
/// e.g. `AlarmSound('adhan_osama', 'assets/audio/adhan_osama.wav', by: 'المؤذن ١')`.
class AlarmSound {
  const AlarmSound(this.id, this.asset, {this.by});
  final String id;
  final String asset;
  final String? by; // reciter name for recorded adhans
  String get iosFile => asset.split('/').last;

  static const List<AlarmSound> all = [
    AlarmSound('dawn', 'assets/audio/dawn.wav'),
    AlarmSound('breeze', 'assets/audio/breeze.wav'),
    AlarmSound('chime', 'assets/audio/chime.wav'),
    // AlarmSound('adhan_osama', 'assets/audio/adhan_osama.wav', by: 'المؤذن ١'),
  ];

  static AlarmSound byId(String id) =>
      all.firstWhere((s) => s.id == id, orElse: () => all.first);
}
