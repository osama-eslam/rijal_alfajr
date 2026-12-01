import 'dart:async';
import 'dart:io' show Platform;

import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../core/ad_config.dart';

/// Pure interstitial frequency rules (unit tested).
class InterstitialPolicy {
  InterstitialPolicy._();

  /// [checkinsSinceLast] includes the check-in that just happened.
  static bool shouldShow({
    required DateTime now,
    required DateTime firstUse,
    required int checkinsSinceLast,
    DateTime? lastShown,
  }) {
    if (now.difference(firstUse) < AdConfig.noInterstitialFirstDays) return false;
    if (checkinsSinceLast < AdConfig.interstitialEveryCheckins) return false;
    if (lastShown != null && now.difference(lastShown) < AdConfig.interstitialMinGap) return false;
    return true;
  }
}

/// AdMob: UMP consent -> ATT (iOS) -> init. Ads fail silently.
class AdsService {
  AdsService._();
  static final instance = AdsService._();

  /// Disabled in tests / before onboarding completes.
  final ValueNotifier<bool> ready = ValueNotifier(false);
  bool _starting = false;
  InterstitialAd? _interstitial;

  Future<void> start() async {
    if (ready.value || _starting || kIsWeb || !(Platform.isAndroid || Platform.isIOS)) return;
    _starting = true;
    try {
      await _consent();
      if (!await ConsentInformation.instance.canRequestAds()) return;
      if (Platform.isIOS) {
        final status = await AppTrackingTransparency.trackingAuthorizationStatus;
        if (status == TrackingStatus.notDetermined) {
          await AppTrackingTransparency.requestTrackingAuthorization();
        }
      }
      await MobileAds.instance.updateRequestConfiguration(
        RequestConfiguration(ageRestrictedTreatment: AgeRestrictedTreatment.unspecified),
      );
      await MobileAds.instance.initialize();
      ready.value = true;
      _loadInterstitial();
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

  /// Returns true if an ad was actually shown.
  bool showInterstitial() {
    final ad = _interstitial;
    if (!ready.value || ad == null) return false;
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
    ad.show();
    _interstitial = null;
    return true;
  }
}
