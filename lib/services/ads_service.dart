import 'dart:async';
import 'dart:io' show Platform;

import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/ad_config.dart';

/// Pure ad frequency rules (unit tested). A religious app: ads are quiet and rare.
class AdPolicy {
  AdPolicy._();

  /// Rewarded "support the app" window: no banners / interstitials.
  static bool adFree(DateTime now, DateTime? adFreeUntil) => adFreeUntil != null && now.isBefore(adFreeUntil);

  static bool sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  /// Interstitial: max 1/day, never in the first 7 days, never within 20 min after
  /// any adhan, never in the first 60 s after app open, never right after a
  /// celebration, never during an ad-free (rewarded) window.
  static bool canShowInterstitial({
    required DateTime now,
    required DateTime firstUse,
    required DateTime appOpenedAt,
    required List<DateTime> adhanTimes,
    DateTime? lastInterstitial,
    DateTime? adFreeUntil,
    DateTime? lastCelebration,
  }) {
    if (now.difference(firstUse) < AdConfig.graceAfterInstall) return false;
    if (adFree(now, adFreeUntil)) return false;
    if (lastInterstitial != null && sameDay(lastInterstitial, now)) return false;
    if (now.difference(appOpenedAt) < AdConfig.afterAppOpen) return false;
    if (lastCelebration != null && now.difference(lastCelebration) < AdConfig.afterCelebration) return false;
    for (final a in adhanTimes) {
      if (!now.isBefore(a) && now.difference(a) < AdConfig.adhanBlackout) return false;
    }
    return true;
  }
}

/// AdMob: UMP consent -> ATT (iOS) -> init. Ads fail silently.
class AdsService {
  AdsService._();
  static final instance = AdsService._();

  static const _kAdFree = 'ads_adfree_until';
  static const _kLastInter = 'ads_last_interstitial';

  /// True once the SDK is initialised (false in tests / before onboarding).
  final ValueNotifier<bool> ready = ValueNotifier(false);

  /// True while the rewarded 24 h ad-free window is active.
  final ValueNotifier<bool> adFree = ValueNotifier(false);

  bool _starting = false;
  InterstitialAd? _interstitial;
  RewardedAd? _rewarded;
  DateTime appOpenedAt = DateTime.now();
  DateTime? lastCelebration;
  DateTime? _adFreeUntil;
  DateTime? _lastInterstitial;
  Timer? _adFreeTimer;

  DateTime? get adFreeUntil => _adFreeUntil;

  Future<void> _loadState() async {
    final p = await SharedPreferences.getInstance();
    _adFreeUntil = DateTime.tryParse(p.getString(_kAdFree) ?? '');
    _lastInterstitial = DateTime.tryParse(p.getString(_kLastInter) ?? '');
    _refreshAdFree();
  }

  void _refreshAdFree() {
    final now = DateTime.now();
    adFree.value = AdPolicy.adFree(now, _adFreeUntil);
    _adFreeTimer?.cancel();
    if (adFree.value) {
      _adFreeTimer = Timer(_adFreeUntil!.difference(now), _refreshAdFree);
    }
  }

  Future<void> start() async {
    // No ads in the store-screenshot build.
    if (const bool.fromEnvironment('DEMO_DATA')) return;
    if (ready.value || _starting || kIsWeb || !(Platform.isAndroid || Platform.isIOS)) return;
    _starting = true;
    try {
      await _loadState();
      await _consent();
      if (!await ConsentInformation.instance.canRequestAds()) return;
      if (Platform.isIOS) {
        final status = await AppTrackingTransparency.trackingAuthorizationStatus;
        if (status == TrackingStatus.notDetermined) {
          await AppTrackingTransparency.requestTrackingAuthorization();
        }
      }
      await MobileAds.instance.updateRequestConfiguration(
        RequestConfiguration(maxAdContentRating: MaxAdContentRating.g),
      );
      await MobileAds.instance.initialize();
      ready.value = true;
      _loadInterstitial();
      _loadRewarded();
    } catch (e) {
      debugPrint('ads init failed: $e');
    } finally {
      _starting = false;
    }
  }

  Future<void> _consent() {
    final done = Completer<void>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () async {
        await ConsentForm.loadAndShowConsentFormIfRequired((_) {});
        if (!done.isCompleted) done.complete();
      },
      (_) {
        if (!done.isCompleted) done.complete();
      },
    );
    return done.future.timeout(const Duration(seconds: 20), onTimeout: () {});
  }

  /// Settings → "Privacy & ad choices": reopens the UMP privacy options form.
  Future<void> showPrivacyOptions() async {
    try {
      await ConsentForm.showPrivacyOptionsForm((_) {});
    } catch (e) {
      debugPrint('privacy options failed: $e');
    }
  }

  void _loadInterstitial() {
    InterstitialAd.load(
      adUnitId: AdConfig.interstitialId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitial = ad,
        onAdFailedToLoad: (_) => _interstitial = null,
      ),
    );
  }

  void _loadRewarded() {
    RewardedAd.load(
      adUnitId: AdConfig.rewardedId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) => _rewarded = ad,
        onAdFailedToLoad: (_) => _rewarded = null,
      ),
    );
  }

  bool get rewardedReady => ready.value && _rewarded != null;

  /// Natural pause (leaving Stats / Challenge to Home). Shows only if every rule passes.
  Future<bool> maybeShowInterstitial({required DateTime firstUse, required List<DateTime> adhanTimes}) async {
    final ad = _interstitial;
    if (!ready.value || ad == null) return false;
    final now = DateTime.now();
    if (!AdPolicy.canShowInterstitial(
      now: now,
      firstUse: firstUse,
      appOpenedAt: appOpenedAt,
      adhanTimes: adhanTimes,
      lastInterstitial: _lastInterstitial,
      adFreeUntil: _adFreeUntil,
      lastCelebration: lastCelebration,
    )) {
      return false;
    }
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        _loadInterstitial();
      },
      onAdFailedToShowFullScreenContent: (a, _) {
        a.dispose();
        _loadInterstitial();
      },
    );
    _interstitial = null;
    _lastInterstitial = now;
    (await SharedPreferences.getInstance()).setString(_kLastInter, now.toIso8601String());
    await ad.show();
    return true;
  }

  /// Opt-in rewarded ad. Returns true when the reward (24 h ad-free) was earned.
  Future<bool> showRewarded() async {
    final ad = _rewarded;
    if (ad == null) return false;
    final earned = Completer<bool>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        _loadRewarded();
        if (!earned.isCompleted) earned.complete(false);
      },
      onAdFailedToShowFullScreenContent: (a, _) {
        a.dispose();
        _loadRewarded();
        if (!earned.isCompleted) earned.complete(false);
      },
    );
    _rewarded = null;
    await ad.show(onUserEarnedReward: (_, _) async {
      _adFreeUntil = DateTime.now().add(AdConfig.rewardAdFree);
      (await SharedPreferences.getInstance()).setString(_kAdFree, _adFreeUntil!.toIso8601String());
      _refreshAdFree();
      if (!earned.isCompleted) earned.complete(true);
    });
    return earned.future;
  }
}
