import 'dart:math' as math;

import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/design_system/components.dart';
import '../../core/design_system/tokens.dart';
import '../../core/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/arabic.dart';
import '../../data/models/quran_models.dart';
import '../../data/quran_repository.dart';
import '../../services/system_channel.dart';
import '../../state/app_state.dart';
import '../share_card/share_card_screen.dart';

/// Smooth vertical mushaf reader (all 604 pages, opens centered on [initial]).
/// Audio recitation can later be added via an `onPlay(AyahRef)` hook on the ayah menu.
class QuranReaderScreen extends StatefulWidget {
  const QuranReaderScreen({super.key, this.initial});
  final AyahRef? initial;

  @override
  State<QuranReaderScreen> createState() => _QuranReaderScreenState();
}

class _QuranReaderScreenState extends State<QuranReaderScreen> {
  final _centerKey = GlobalKey();
  final _pageKeys = <int, GlobalKey>{};
  final ValueNotifier<int> _current = ValueNotifier(1);
  int? _startPage;
  AyahRef? _highlight;
  bool _screenOn = false;

  @override
  void initState() {
    super.initState();
    _highlight = widget.initial;
    context.read<QuranController>().ensureLoaded();
    if (context.read<SettingsController>().settings.keepScreenOn) {
      _screenOn = true;
      SystemChannel.keepScreenOn(true);
    }
  }

  @override
  void dispose() {
    if (_screenOn) SystemChannel.keepScreenOn(false);
    SystemChannel.stopAsset();
    _current.dispose();
    super.dispose();
  }

  GlobalKey _keyFor(int page) => _pageKeys.putIfAbsent(page, GlobalKey.new);

  void _updateVisible(QuranRepository repo) {
    final threshold = MediaQuery.paddingOf(context).top + kToolbarHeight + 40;
    for (final e in _pageKeys.entries) {
      final ctx = e.value.currentContext;
      if (ctx == null) continue;
      final box = ctx.findRenderObject() as RenderBox?;
      if (box == null || !box.attached) continue;
      final top = box.localToGlobal(Offset.zero).dy;
      if (top <= threshold && top + box.size.height > threshold) {
        if (_current.value != e.key) {
          _current.value = e.key;
          final q = context.read<QuranController>();
          final first = repo.pageStart(e.key);
          final keep = q.lastRead != null && repo.pageOf(q.lastRead!) == e.key;
          if (!keep) q.setLastRead(first);
        }
        break;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final quran = context.watch<QuranController>();
    final repo = quran.repo;
    final c = AppColors.of(context);
    if (repo == null) {
      return Scaffold(appBar: AppBar(), body: const SingleChildScrollView(child: Skeleton(height: 120, count: 5)));
    }
    if (_startPage == null) {
      final r = widget.initial ?? quran.lastRead ?? const AyahRef(1, 1);
      _startPage = repo.pageOf(r);
      _current.value = _startPage!;
      WidgetsBinding.instance.addPostFrameCallback((_) => quran.setLastRead(r));
    }
    final start = _startPage!;
    return Scaffold(
      backgroundColor: c.quranPaper,
      appBar: AppBar(
        backgroundColor: c.quranPaper,
        title: ValueListenableBuilder<int>(
          valueListenable: _current,
          builder: (context, page, _) {
            final r = repo.pageStart(page);
            final s = repo.surahs[r.surah - 1];
            return Column(
              children: [
                Text(context.lang == 'ar' ? s.nameAr : s.nameTr, style: Theme.of(context).textTheme.titleMedium),
                Text('${l.juzN(repo.juzOf(r))} · ${l.pageN(page)}', style: Theme.of(context).textTheme.bodySmall),
              ],
            );
          },
        ),
        actions: [
          IconButton(tooltip: l.readerOptions, icon: const Icon(Icons.text_fields), onPressed: () => _options(context)),
        ],
      ),
      bottomNavigationBar: const RecitationBar(),
      body: NotificationListener<ScrollEndNotification>(
        onNotification: (_) {
          _updateVisible(repo);
          return false;
        },
        child: CustomScrollView(
          center: _centerKey,
          slivers: [
            SliverList.builder(
              itemCount: start - 1,
              itemBuilder: (context, i) {
                final page = start - 1 - i;
                return _MushafPage(key: _keyFor(page), page: page, repo: repo, highlight: _highlight);
              },
            ),
            SliverList.builder(
              key: _centerKey,
              itemCount: QuranRepository.totalPages - start + 1,
              itemBuilder: (context, i) {
                final page = start + i;
                return _MushafPage(key: _keyFor(page), page: page, repo: repo, highlight: _highlight);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _options(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => Consumer<SettingsController>(
        builder: (ctx, s, _) {
          final l = ctx.l;
          final st = s.settings;
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(Space.md, 0, Space.md, Space.md),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l.readerOptions, style: Theme.of(ctx).textTheme.titleLarge),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: Space.xs),
                    child: Text(l.quranGestures, textAlign: TextAlign.center, style: Theme.of(ctx).textTheme.bodySmall),
                  ),
                  Row(
                    children: [
                      Text(l.fontSize),
                      Expanded(
                        child: Slider(
                          value: st.quranFontSize,
                          min: 18,
                          max: 44,
                          divisions: 13,
                          onChanged: (v) => s.update((x) => x.copyWith(quranFontSize: v), reschedule: false),
                        ),
                      ),
                    ],
                  ),
                  SwitchListTile(
                    title: Text(l.showTafsir),
                    value: st.showTafsir,
                    onChanged: (v) => s.update((x) => x.copyWith(showTafsir: v), reschedule: false),
                  ),
                  SwitchListTile(
                    title: Text(l.showTranslation),
                    subtitle: Text(l.translationName),
                    value: st.showTranslation,
                    onChanged: (v) => s.update((x) => x.copyWith(showTranslation: v), reschedule: false),
                  ),
                  SwitchListTile(
                    title: Text(l.keepScreenOn),
                    value: st.keepScreenOn,
                    onChanged: (v) {
                      s.update((x) => x.copyWith(keepScreenOn: v), reschedule: false);
                      _screenOn = v;
                      SystemChannel.keepScreenOn(v);
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// One mushaf page rendered as flowing text, or per-ayah blocks when layers are on.
class _MushafPage extends StatefulWidget {
  const _MushafPage({super.key, required this.page, required this.repo, this.highlight});
  final int page;
  final QuranRepository repo;
  final AyahRef? highlight;

  @override
  State<_MushafPage> createState() => _MushafPageState();
}

class _MushafPageState extends State<_MushafPage> {
  List<String>? _tafsir;
  List<String>? _trans;
  AyahRef? _doubleTapRef;

  Future<void> _loadLayers(bool tafsir, bool trans) async {
    if (tafsir && _tafsir == null) {
      final t = await widget.repo.layer('ar_muyassar');
      if (mounted) setState(() => _tafsir = t);
    }
    if (trans && _trans == null) {
      final t = await widget.repo.layer('en_sahih');
      if (mounted) setState(() => _trans = t);
    }
  }

  /// One paragraph of ayahs. Gestures: tap = menu, double-tap = recite,
  /// long-press = tafsir. The touched ayah is found from the text offset.
  Widget _paragraph(List<AyahRef> refs, TextStyle quranStyle, AppColors c, QuranController quran, double fontSize) {
    final repo = widget.repo;
    final key = GlobalKey();
    final spans = <InlineSpan>[];
    final ranges = <(int, int, AyahRef)>[];
    var pos = 0;
    for (final r in refs) {
      final text = '${repo.displayText(r)} ';
      final start = pos;
      final hl = r == widget.highlight;
      spans.add(TextSpan(text: text, style: hl ? TextStyle(backgroundColor: c.accent.withValues(alpha: 0.18)) : null));
      pos += text.length;
      spans.add(WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: AyahMarker(
          number: r.ayah,
          size: fontSize * 1.25,
          color: repo.isSajda(r) ? Palette.rose : (quran.isBookmarked(r) ? Palette.sunrise : c.accent),
        ),
      ));
      pos += 1;
      spans.add(const TextSpan(text: ' '));
      pos += 1;
      ranges.add((start, pos, r));
    }
    AyahRef? hit(Offset local) {
      final ro = key.currentContext?.findRenderObject();
      if (ro is! RenderParagraph) return null;
      final o = ro.getPositionForOffset(local).offset;
      for (final (s, e, r) in ranges) {
        if (o >= s && o < e) return r;
      }
      return ranges.isEmpty ? null : ranges.last.$3;
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapUp: (d) {
        final r = hit(d.localPosition);
        if (r != null) showAyahMenu(context, repo, r);
      },
      onDoubleTapDown: (d) => _doubleTapRef = hit(d.localPosition),
      onDoubleTap: () {
        final r = _doubleTapRef;
        if (r == null) return;
        HapticFeedback.selectionClick();
        RecitationBar.play(context, r);
      },
      onLongPressStart: (d) {
        final r = hit(d.localPosition);
        if (r == null) return;
        HapticFeedback.mediumImpact();
        final surah = repo.surahs[r.surah - 1];
        _showLayers(context, repo, r, context.l.ayahRef(context.lang == 'ar' ? surah.nameAr : surah.nameTr, r.ayah));
      },
      child: RichText(
        key: key,
        textAlign: TextAlign.justify,
        textDirection: TextDirection.rtl,
        textScaler: MediaQuery.textScalerOf(context),
        text: TextSpan(style: quranStyle, children: spans),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final st = context.watch<SettingsController>().settings;
    final quran = context.watch<QuranController>();
    final c = AppColors.of(context);
    final repo = widget.repo;
    final layers = st.showTafsir || st.showTranslation;
    if (layers) _loadLayers(st.showTafsir, st.showTranslation);
    final ayahs = repo.ayahsOnPage(widget.page);
    final quranStyle = TextStyle(fontFamily: TypeScale.quran, fontSize: st.quranFontSize, height: 2.15, color: c.quranInk);

    final children = <Widget>[];
    var run = <AyahRef>[];
    void flush() {
      if (run.isEmpty) return;
      children.add(_paragraph(run, quranStyle, c, quran, st.quranFontSize));
      run = [];
    }

    for (final r in ayahs) {
      if (r.ayah == 1) {
        flush();
        children.add(SurahHeader(surah: repo.surahs[r.surah - 1], bismillah: r.surah != 1 && r.surah != 9 ? repo.bismillah : null));
      }
      if (layers) {
        children.add(_paragraph([r], quranStyle, c, quran, st.quranFontSize));
        final g = repo.globalIndex(r);
        if (st.showTafsir && _tafsir != null) {
          children.add(_LayerText(text: _tafsir![g], rtl: true));
        }
        if (st.showTranslation && _trans != null) {
          children.add(_LayerText(text: _trans![g], rtl: false));
        }
        children.add(const Divider(height: Space.lg));
      } else {
        run.add(r);
      }
    }
    flush();

    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.md, Space.xs, Space.md, Space.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...children,
          const SizedBox(height: Space.xs),
          Row(
            children: [
              Expanded(child: Divider(color: c.cardBorder)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Space.sm),
                child: Text(
                  context.lang == 'ar' ? Arabic.toArabicDigits(widget.page) : '${widget.page}',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(color: c.muted),
                ),
              ),
              Expanded(child: Divider(color: c.cardBorder)),
            ],
          ),
        ],
      ),
    );
  }
}

class _LayerText extends StatelessWidget {
  const _LayerText({required this.text, required this.rtl});
  final String text;
  final bool rtl;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
      margin: const EdgeInsets.only(top: Space.xs),
      padding: const EdgeInsets.all(Space.sm),
      decoration: BoxDecoration(color: c.accent.withValues(alpha: 0.07), borderRadius: Radii.chip),
      child: Text(text,
          textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: c.quranInk.withValues(alpha: 0.85))),
    );
  }
}

/// Ornamental surah header with Bismillah.
class SurahHeader extends StatelessWidget {
  const SurahHeader({super.key, required this.surah, this.bismillah});
  final Surah surah;
  final String? bismillah;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final l = context.l;
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.symmetric(vertical: Space.sm),
          padding: const EdgeInsets.symmetric(vertical: Space.sm, horizontal: Space.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Radii.md),
            border: Border.all(color: c.accent, width: 1.4),
            gradient: LinearGradient(colors: [
              c.accent.withValues(alpha: 0.05),
              c.accent.withValues(alpha: 0.18),
              c.accent.withValues(alpha: 0.05),
            ]),
          ),
          child: Row(
            children: [
              Icon(Icons.star_border_purple500_rounded, color: c.accent, size: 18),
              Expanded(
                child: Column(
                  children: [
                    Text('سُورَةُ ${surah.nameAr}',
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(fontFamily: TypeScale.quran, fontSize: 24, color: c.quranInk)),
                    Text(l.surahInfo(surah.meccan ? l.meccan : l.medinan, surah.ayahCount),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: c.muted)),
                  ],
                ),
              ),
              Icon(Icons.star_border_purple500_rounded, color: c.accent, size: 18),
            ],
          ),
        ),
        if (bismillah != null)
          Padding(
            padding: const EdgeInsets.only(bottom: Space.xs),
            child: Text(bismillah!,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: TextStyle(fontFamily: TypeScale.quran, fontSize: 24, color: c.quranInk, height: 2)),
          ),
      ],
    );
  }
}

/// Ayah number inside an ornamental rosette.
class AyahMarker extends StatelessWidget {
  const AyahMarker({super.key, required this.number, required this.size, required this.color});
  final int number;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: AyahMarkerPainter(color),
        child: Center(
          child: Text(
            Arabic.toArabicDigits(number),
            textScaler: TextScaler.noScaling,
            style: TextStyle(fontFamily: TypeScale.ui, fontSize: size * (number > 99 ? 0.3 : 0.38), fontWeight: FontWeight.w700, color: color, height: 1),
          ),
        ),
      ),
    );
  }
}

class AyahMarkerPainter extends CustomPainter {
  AyahMarkerPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 * 0.92;
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1, size.width / 28);
    // eight-pointed star (two rotated squares) + inner circle
    for (final rot in [0.0, math.pi / 4]) {
      final path = Path();
      for (var i = 0; i < 4; i++) {
        final a = rot + i * math.pi / 2 + math.pi / 4;
        final o = c + Offset(math.cos(a) * r, math.sin(a) * r);
        i == 0 ? path.moveTo(o.dx, o.dy) : path.lineTo(o.dx, o.dy);
      }
      path.close();
      canvas.drawPath(path, p);
    }
    canvas.drawCircle(c, r * 0.68, p);
    canvas.drawCircle(c, r * 0.68, Paint()..color = color.withValues(alpha: 0.08));
  }

  @override
  bool shouldRepaint(AyahMarkerPainter o) => o.color != color;
}

/// Long-press menu: copy, share as card, bookmark, tafsir/translation.
Future<void> showAyahMenu(BuildContext context, QuranRepository repo, AyahRef r) {
  HapticFeedback.selectionClick();
  final l = context.l;
  final surah = repo.surahs[r.surah - 1];
  final label = l.ayahRef(context.lang == 'ar' ? surah.nameAr : surah.nameTr, r.ayah);
  final text = repo.text(r);
  return showModalBottomSheet<void>(
    context: context,
    builder: (ctx) {
      final quran = ctx.read<QuranController>();
      final marked = quran.isBookmarked(r);
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: Theme.of(ctx).textTheme.titleMedium),
            ListTile(
              leading: const Icon(Icons.play_circle_fill_rounded),
              title: Text(l.listenAyah),
              subtitle: Text(l.reciterName(ctx.read<SettingsController>().settings.reciter)),
              onTap: () {
                Navigator.pop(ctx);
                RecitationBar.play(context, r);
              },
            ),
            ListTile(
              leading: const Icon(Icons.copy),
              title: Text(l.copyAyah),
              onTap: () {
                Clipboard.setData(ClipboardData(text: '$text\n[$label]'));
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.copied)));
              },
            ),
            ListTile(
              leading: const Icon(Icons.ios_share),
              title: Text(l.shareAyah),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.push(context, MaterialPageRoute<void>(builder: (_) => AyahCardScreen(text: text, label: label)));
              },
            ),
            ListTile(
              leading: Icon(marked ? Icons.bookmark_remove_outlined : Icons.bookmark_add_outlined),
              title: Text(marked ? l.delete : l.addBookmark),
              onTap: () async {
                Navigator.pop(ctx);
                if (marked) {
                  await quran.removeBookmark(r);
                  return;
                }
                final note = TextEditingController();
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (d) => AlertDialog(
                    title: Text(l.addBookmark),
                    content: TextField(controller: note, decoration: InputDecoration(labelText: l.bookmarkNote)),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(d, false), child: Text(l.cancel)),
                      FilledButton(onPressed: () => Navigator.pop(d, true), child: Text(l.save)),
                    ],
                  ),
                );
                if (ok == true) {
                  await quran.addBookmark(r, note.text.trim());
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.bookmarkAdded)));
                  }
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.lightbulb_outline),
              title: Text('${l.showTafsir} / ${l.showTranslation}'),
              onTap: () {
                Navigator.pop(ctx);
                _showLayers(context, repo, r, label);
              },
            ),
          ],
        ),
      );
    },
  );
}

Future<void> _showLayers(BuildContext context, QuranRepository repo, AyahRef r, String label) async {
  final l = context.l;
  final g = repo.globalIndex(r);
  final results = await Future.wait([repo.layer('ar_muyassar'), repo.layer('en_sahih')]);
  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      builder: (ctx, sc) => ListView(
        controller: sc,
        padding: const EdgeInsets.all(Space.md),
        children: [
          Text(label, style: Theme.of(ctx).textTheme.titleMedium, textAlign: TextAlign.center),
          const SizedBox(height: Space.sm),
          Text(repo.text(r),
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: TypeScale.quran, fontSize: 24, height: 2, color: AppColors.of(ctx).quranInk)),
          SectionHeader(l.showTafsir),
          Text(results[0][g], textDirection: TextDirection.rtl),
          SectionHeader(l.translationName),
          Text(results[1][g], textDirection: TextDirection.ltr),
          const SizedBox(height: Space.md),
          Text('Tanzil.net', style: Theme.of(ctx).textTheme.bodySmall, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}


/// Mini player shown while an ayah is being recited (online, chosen reciter).
class RecitationBar extends StatelessWidget {
  const RecitationBar({super.key});

  static final ValueNotifier<AyahRef?> current = ValueNotifier(null);

  static void play(BuildContext context, AyahRef r) {
    final reciter = Reciter.byId(context.read<SettingsController>().settings.reciter);
    current.value = r;
    SystemChannel.playUrl(reciter.url(r.surah, r.ayah));
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([SystemChannel.audioState, current]),
      builder: (context, _) {
        final state = SystemChannel.audioState.value;
        final r = current.value;
        final show = r != null && (state == 'loading' || state == 'playing' || state == 'error');
        final l = context.l;
        final c = AppColors.of(context);
        final t = Theme.of(context).textTheme;
        final repo = context.read<QuranController>().repo;
        final reciter = context.read<SettingsController>().settings.reciter;
        return AnimatedSize(
          duration: const Duration(milliseconds: 250),
          child: !show || repo == null
              ? const SizedBox(width: double.infinity)
              : SafeArea(
                  top: false,
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(Space.md, 0, Space.md, Space.sm),
                    padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.xs),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [c.accent.withValues(alpha: 0.25), c.accent.withValues(alpha: 0.08)]),
                      borderRadius: Radii.pill,
                      border: Border.all(color: c.accent.withValues(alpha: 0.5)),
                    ),
                    child: Row(
                      children: [
                        if (state == 'loading')
                          const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                        else if (state == 'error')
                          const Icon(Icons.wifi_off_rounded, color: Palette.rose)
                        else
                          Icon(Icons.graphic_eq_rounded, color: c.accent),
                        const SizedBox(width: Space.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                state == 'error'
                                    ? l.recitationError
                                    : l.reciting(l.ayahRef(
                                        context.lang == 'ar' ? repo.surahs[r.surah - 1].nameAr : repo.surahs[r.surah - 1].nameTr,
                                        r.ayah)),
                                style: t.titleSmall,
                                maxLines: 2,
                              ),
                              if (state != 'error') Text(l.reciterName(reciter), style: t.bodySmall),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: l.stop,
                          icon: Icon(Icons.stop_circle_rounded, color: c.accent, size: 32),
                          onPressed: () {
                            current.value = null;
                            SystemChannel.stopAsset();
                          },
                        ),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }
}
