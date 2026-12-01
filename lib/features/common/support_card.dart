import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/design_system/components.dart';
import '../../core/design_system/tokens.dart';
import '../../core/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/prayer.dart';
import '../../services/ads_service.dart';
import '../../state/app_state.dart';

/// Opt-in rewarded ad: "support the app, remove ads for 24 h". Never auto-shown.
class SupportCard extends StatefulWidget {
  const SupportCard({super.key});

  @override
  State<SupportCard> createState() => _SupportCardState();
}

class _SupportCardState extends State<SupportCard> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final ads = AdsService.instance;
    return AnimatedBuilder(
      animation: Listenable.merge([ads.ready, ads.adFree]),
      builder: (context, _) {
        if (!ads.ready.value) return const SizedBox.shrink();
        final l = context.l;
        final c = AppColors.of(context);
        final t = Theme.of(context).textTheme;
        if (ads.adFree.value) {
          return GlassCard(
            margin: const EdgeInsets.only(top: Space.md),
            child: Row(
              children: [
                Icon(Icons.favorite_rounded, color: c.accent),
                const SizedBox(width: Space.sm),
                Expanded(
                  child: Text(l.adFreeActive(Fmt.time(ads.adFreeUntil!, context.lang)), style: t.bodyMedium),
                ),
              ],
            ),
          );
        }
        return GlassCard(
          margin: const EdgeInsets.only(top: Space.md),
          child: Row(
            children: [
              const IconBadge(Icons.volunteer_activism_rounded, size: 46),
              const SizedBox(width: Space.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.supportTitle, style: t.titleSmall),
                    Text(l.supportBody, style: t.bodySmall),
                  ],
                ),
              ),
              const SizedBox(width: Space.xs),
              _busy
                  ? const SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2.5))
                  : FilledButton(
                      style: FilledButton.styleFrom(minimumSize: const Size(64, 42), shape: const StadiumBorder()),
                      onPressed: () async {
                        final messenger = ScaffoldMessenger.of(context);
                        if (!ads.rewardedReady) {
                          messenger.showSnackBar(SnackBar(content: Text(l.supportUnavailable)));
                          return;
                        }
                        setState(() => _busy = true);
                        final ok = await ads.showRewarded();
                        if (!mounted) return;
                        setState(() => _busy = false);
                        if (ok) messenger.showSnackBar(SnackBar(content: Text(l.supportThanks)));
                      },
                      child: Text(l.supportButton),
                    ),
            ],
          ),
        );
      },
    );
  }
}

/// Natural pause (leaving Stats / Challenge back to Home): maybe one rare interstitial.
void naturalPauseAd(BuildContext context) {
  final s = context.read<SettingsController>();
  final t = s.today;
  AdsService.instance.maybeShowInterstitial(
    firstUse: s.settings.firstUse,
    adhanTimes: [for (final p in PrayerX.obligatory) t.of(p)],
  );
}

/// Settings tile that reopens the UMP privacy / consent form.
class AdChoicesTile extends StatelessWidget {
  const AdChoicesTile({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return ListTile(
      leading: const Icon(Icons.privacy_tip_outlined),
      title: Text(l.privacyAdChoices),
      subtitle: Text(l.privacyAdChoicesDesc),
      trailing: const Icon(Icons.chevron_right),
      onTap: AdsService.instance.showPrivacyOptions,
    );
  }
}
