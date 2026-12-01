import 'dart:io' show Platform;

/// AdMob configuration. These are Google's OFFICIAL TEST IDs.
/// REPLACE_ME: put your real ad unit ids here before release.
/// The App IDs live in android/app/src/main/AndroidManifest.xml and
/// ios/Runner/Info.plist (both marked REPLACE_ME).
class AdConfig {
  AdConfig._();

  // REPLACE_ME
  static const String _androidBanner = 'ca-app-pub-3940256099942544/6300978111';
  // REPLACE_ME
  static const String _iosBanner = 'ca-app-pub-3940256099942544/2934735716';
  // REPLACE_ME
  static const String _androidInterstitial = 'ca-app-pub-3940256099942544/1033173712';
  // REPLACE_ME
  static const String _iosInterstitial = 'ca-app-pub-3940256099942544/4411468910';

  static String get bannerId => Platform.isIOS ? _iosBanner : _androidBanner;
  static String get interstitialId =>
      Platform.isIOS ? _iosInterstitial : _androidInterstitial;

  /// Interstitial policy.
  static const int interstitialEveryCheckins = 3;
  static const Duration interstitialMinGap = Duration(minutes: 10);
  static const Duration noInterstitialFirstDays = Duration(days: 3);
}
