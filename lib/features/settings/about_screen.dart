import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants.dart';
import '../../core/design_system/components.dart';
import '../../core/design_system/tokens.dart';
import '../../core/l10n.dart';

/// About: disclaimer, privacy, Tanzil attribution (required by its licence), font licences.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(l.about)),
      body: ListView(
        padding: const EdgeInsets.all(Space.md),
        children: [
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(Radii.lg),
              child: Image.asset('assets/images/app_icon.png', width: 96, height: 96),
            ),
          ),
          const SizedBox(height: Space.sm),
          Text(l.appName, style: t.headlineSmall, textAlign: TextAlign.center),
          Text(l.version('1.0.0'), style: t.bodySmall, textAlign: TextAlign.center),
          const SizedBox(height: Space.md),
          GlassCard(child: Text(l.disclaimer, style: t.bodyMedium)),
          SectionHeader(l.privacy, icon: Icons.privacy_tip_outlined),
          GlassCard(child: Text(l.privacyBody, style: t.bodyMedium)),
          SectionHeader(l.sourcesTitle, icon: Icons.source_outlined),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.aboutQuranText, style: t.bodyMedium),
                TextButton.icon(
                  onPressed: () => launchUrl(Uri.parse(AppConstants.tanzilUrl), mode: LaunchMode.externalApplication),
                  icon: const Icon(Icons.open_in_new),
                  label: const Text('tanzil.net'),
                ),
                const Divider(),
                Text(l.adhkarSourceNote, style: t.bodyMedium),
                const Divider(),
                Text(l.fontsCredit, style: t.bodyMedium),
              ],
            ),
          ),
          const SizedBox(height: Space.md),
          OutlinedButton.icon(
            onPressed: () => showLicensePage(context: context, applicationName: l.appName, applicationVersion: '1.0.0'),
            icon: const Icon(Icons.article_outlined),
            label: Text(l.licenses),
          ),
        ],
      ),
    );
  }
}
