import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ad_config.dart';
import '../../services/ads_service.dart';

/// Adaptive anchored banner. Collapses to nothing when ads are not ready or fail.
class AdBanner extends StatefulWidget {
  const AdBanner({super.key});

  @override
  State<AdBanner> createState() => _AdBannerState();
}

class _AdBannerState extends State<AdBanner> {
  BannerAd? _ad;
  bool _loaded = false;
  int? _width;

  @override
  void initState() {
    super.initState();
    AdsService.instance.ready.addListener(_maybeLoad);
    AdsService.instance.adFree.addListener(_onAdFree);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _maybeLoad();
  }

  void _onAdFree() {
    if (mounted) setState(() {});
  }

  Future<void> _maybeLoad() async {
    if (!AdsService.instance.ready.value || AdsService.instance.adFree.value || !mounted) return;
    final w = MediaQuery.sizeOf(context).width.truncate();
    if (_ad != null && _width == w) return;
    _width = w;
    final size = await AdSize.getLargeAnchoredAdaptiveBannerAdSize(w);
    if (size == null || !mounted) return;
    _ad?.dispose();
    _loaded = false;
    _ad = BannerAd(
      adUnitId: AdConfig.bannerId,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, _) {
          ad.dispose();
          if (mounted) {
            setState(() {
              _ad = null;
              _loaded = false;
            });
          }
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    AdsService.instance.ready.removeListener(_maybeLoad);
    AdsService.instance.adFree.removeListener(_onAdFree);
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    if (!_loaded || ad == null || AdsService.instance.adFree.value) return const SizedBox.shrink();
    // 16 dp breathing room from any button above.
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: SizedBox(
        width: ad.size.width.toDouble(),
        height: ad.size.height.toDouble(),
        child: AdWidget(ad: ad),
      ),
    );
  }
}
