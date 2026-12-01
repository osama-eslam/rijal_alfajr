import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';

/// AdMob configuration — the ONLY place with ad unit ids (+ the Android App ID
/// in AndroidManifest.xml and the iOS App ID in Info.plist).
///
/// Safety against invalid traffic: real ads are used ONLY when the app is
/// built with `--dart-define=REAL_ADS=true` and not in debug mode. The test
/// APK is built without the flag, so it always shows Google TEST ads.
class AdConfig {
  AdConfig._();

  static const bool _realAdsFlag = bool.fromEnvironment('REAL_ADS');
  static bool get useRealAds => _realAdsFlag && !kDebugMode;

  // ---- Android (real, publisher pub-7122533733437182)
  static const String _androidBanner = 'ca-app-pub-7122533733437182/9884958712';
  static const String _androidRewarded = 'ca-app-pub-7122533733437182/4600842440';
  static const String _androidInterstitial = 'ca-app-pub-7122533733437182/4719215764';

  // ---- iOS: Google's official TEST ids until iOS ad units exist.
  static const String _iosBanner = 'ca-app-pub-3940256099942544/2934735716'; // REPLACE_ME_IOS
  static const String _iosRewarded = 'ca-app-pub-3940256099942544/1712485313'; // REPLACE_ME_IOS
  static const String _iosInterstitial = 'ca-app-pub-3940256099942544/4411468910'; // REPLACE_ME_IOS

  // ---- Google's official TEST ids (used whenever useRealAds == false)
  static const String _testAndroidBanner = 'ca-app-pub-3940256099942544/6300978111';
  static const String _testAndroidRewarded = 'ca-app-pub-3940256099942544/5224354917';
  static const String _testAndroidInterstitial = 'ca-app-pub-3940256099942544/1033173712';
  static const String _testIosBanner = 'ca-app-pub-3940256099942544/2934735716';
  static const String _testIosRewarded = 'ca-app-pub-3940256099942544/1712485313';
  static const String _testIosInterstitial = 'ca-app-pub-3940256099942544/4411468910';

  static String _pick({required String android, required String ios, required String testAndroid, required String testIos}) {
    if (Platform.isIOS) return useRealAds ? ios : testIos;
    return useRealAds ? android : testAndroid;
  }

  static String get bannerId => _pick(android: _androidBanner, ios: _iosBanner, testAndroid: _testAndroidBanner, testIos: _testIosBanner);
  static String get rewardedId =>
      _pick(android: _androidRewarded, ios: _iosRewarded, testAndroid: _testAndroidRewarded, testIos: _testIosRewarded);
  static String get interstitialId => _pick(
      android: _androidInterstitial, ios: _iosInterstitial, testAndroid: _testAndroidInterstitial, testIos: _testIosInterstitial);

  // ---- Placement policy (see AdPolicy)
  static const Duration graceAfterInstall = Duration(days: 7);
  static const Duration adhanBlackout = Duration(minutes: 20);
  static const Duration afterAppOpen = Duration(seconds: 60);
  static const Duration afterCelebration = Duration(minutes: 3);
  static const Duration rewardAdFree = Duration(hours: 24);
}
