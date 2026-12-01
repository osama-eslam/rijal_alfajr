import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/design_system/components.dart';
import '../../core/design_system/tokens.dart';
import '../../core/l10n.dart';
import '../../data/ranks_achievements.dart';
import '../../state/app_state.dart';

/// Renders a RepaintBoundary to PNG and shares it.
Future<void> shareBoundary(GlobalKey key, String text, String fileName) async {
  final boundary = key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
  if (boundary == null) return;
  final image = await boundary.toImage(pixelRatio: 3);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  if (bytes == null) return;
  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/$fileName.png');
  await file.writeAsBytes(bytes.buffer.asUint8List());
  await SharePlus.instance.share(ShareParams(files: [XFile(file.path)], text: text));
}

/// Streak share card (no personal data except the optional typed name).
class ShareCardScreen extends StatefulWidget {
  const ShareCardScreen({super.key});

  @override
  State<ShareCardScreen> createState() => _ShareCardScreenState();
}

class _ShareCardScreenState extends State<ShareCardScreen> {
  final _key = GlobalKey();
  late final TextEditingController _name =
      TextEditingController(text: context.read<SettingsController>().settings.displayName);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final stats = context.watch<ProgressController>().stats;
    final rank = rankFor(stats.longest);
    return Scaffold(
      appBar: AppBar(title: Text(l.shareTitle)),
      body: ListView(
        padding: const EdgeInsets.all(Space.md),
        children: [
          RepaintBoundary(
            key: _key,
            child: _CardFrame(
              children: [
                const Icon(Icons.nightlight_round, color: Palette.gold, size: 48),
                const SizedBox(height: Space.sm),
                Text(l.appName, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800)),
                const SizedBox(height: Space.lg),
                Text('${stats.current}', style: const TextStyle(color: Palette.gold, fontSize: 72, fontWeight: FontWeight.w800, height: 1)),
                Text(l.shareStreak(stats.current), style: const TextStyle(color: Colors.white, fontSize: 18)),
                if (rank != null) ...[
                  const SizedBox(height: Space.sm),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.xs),
                    decoration: BoxDecoration(color: Palette.gold.withValues(alpha: 0.2), borderRadius: Radii.chip),
                    child: Text(l.rank(rank), style: const TextStyle(color: Palette.goldSoft, fontWeight: FontWeight.w700)),
                  ),
                ],
                if (_name.text.trim().isNotEmpty) ...[
                  const SizedBox(height: Space.md),
                  Text(_name.text.trim(), style: const TextStyle(color: Colors.white70, fontSize: 16)),
                ],
                const SizedBox(height: Space.lg),
                Text(l.shareJoin, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          const SizedBox(height: Space.md),
          TextField(
            controller: _name,
            maxLength: 30,
            decoration: InputDecoration(labelText: l.shareNameHint),
            onChanged: (_) => setState(() {}),
          ),
          GoldButton(
            label: l.shareButton,
            icon: Icons.ios_share,
            onPressed: () => shareBoundary(_key, l.shareText, 'rijal_alfajr_streak'),
          ),
        ],
      ),
    );
  }
}

/// Ayah share card.
class AyahCardScreen extends StatelessWidget {
  AyahCardScreen({super.key, required this.text, required this.label});
  final String text;
  final String label;
  final _key = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.shareAyah)),
      body: ListView(
        padding: const EdgeInsets.all(Space.md),
        children: [
          RepaintBoundary(
            key: _key,
            child: _CardFrame(
              children: [
                Text(
                  text,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  style: const TextStyle(fontFamily: TypeScale.quran, color: Colors.white, fontSize: 26, height: 2),
                ),
                const SizedBox(height: Space.md),
                Text(label, style: const TextStyle(color: Palette.goldSoft, fontWeight: FontWeight.w700)),
                const SizedBox(height: Space.md),
                Text(l.appName, style: const TextStyle(color: Colors.white54, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(height: Space.md),
          GoldButton(
            label: l.share,
            icon: Icons.ios_share,
            onPressed: () => shareBoundary(_key, '$text\n[$label]', 'rijal_alfajr_ayah'),
          ),
        ],
      ),
    );
  }
}

class _CardFrame extends StatelessWidget {
  const _CardFrame({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Space.xl),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Radii.xl),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Palette.navyDeep, Palette.indigo, Color(0xFF8A5A86), Palette.sunrise],
          stops: [0, 0.55, 0.85, 1],
        ),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: children),
    );
  }
}
