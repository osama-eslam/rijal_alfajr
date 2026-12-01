import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/design_system/components.dart';
import '../../core/design_system/tokens.dart';
import '../../core/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/arabic.dart';
import '../../data/models/quran_models.dart';
import '../../data/quran_repository.dart';
import '../../state/app_state.dart';
import '../common/ad_banner.dart';
import 'bookmarks_screen.dart';
import 'quran_reader_screen.dart';
import 'quran_search_screen.dart';
import 'wird_screen.dart';

/// Quran index: Surahs · Juz · Hizb · Pages, with continue-reading and wird.
class QuranIndexScreen extends StatefulWidget {
  const QuranIndexScreen({super.key});

  @override
  State<QuranIndexScreen> createState() => _QuranIndexScreenState();
}

class _QuranIndexScreenState extends State<QuranIndexScreen> {
  String _q = '';

  @override
  void initState() {
    super.initState();
    context.read<QuranController>().ensureLoaded();
  }

  void _open(AyahRef r) =>
      Navigator.push(context, MaterialPageRoute<void>(builder: (_) => QuranReaderScreen(initial: r)));

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final quran = context.watch<QuranController>();
    final repo = quran.repo;
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(l.quranTitle),
          actions: [
            IconButton(
              tooltip: l.searchQuran,
              icon: const Icon(Icons.search),
              onPressed: repo == null
                  ? null
                  : () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const QuranSearchScreen())),
            ),
            IconButton(
              tooltip: l.bookmarks,
              icon: const Icon(Icons.bookmarks_outlined),
              onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const BookmarksScreen())),
            ),
          ],
          bottom: TabBar(
            isScrollable: false,
            tabs: [Tab(text: l.tabSurahs), Tab(text: l.tabJuz), Tab(text: l.tabHizb), Tab(text: l.tabPages)],
          ),
        ),
        body: repo == null
            ? (quran.error != null
                ? EmptyState(icon: Icons.error_outline, message: l.errorGeneric)
                : const SingleChildScrollView(child: Skeleton()))
            : Column(
                children: [
                  _TopCards(repo: repo, onOpen: _open),
                  Expanded(
                    child: TabBarView(
                      children: [
                        _surahs(repo),
                        _numbered(repo.juzCount, (i) => l.juzN(i), (i) => repo.juzStart(i), repo),
                        _numbered(repo.hizbCount, (i) => l.hizbN(i), (i) => repo.hizbStart(i), repo),
                        _pages(repo),
                      ],
                    ),
                  ),
                  const AdBanner(),
                ],
              ),
      ),
    );
  }

  Widget _surahs(QuranRepository repo) {
    final l = context.l;
    final list = repo.searchSurah(_q);
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(Space.md, 0, Space.md, Space.md),
      itemCount: list.length + 1,
      itemBuilder: (context, i) {
        if (i == 0) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: Space.sm),
            child: TextField(
              onChanged: (v) => setState(() => _q = v),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l.searchSurahHint,
                filled: true,
                isDense: true,
                border: OutlineInputBorder(borderRadius: Radii.chip, borderSide: BorderSide.none),
              ),
            ),
          );
        }
        final s = list[i - 1];
        return _SurahTile(surah: s, onTap: () => _open(AyahRef(s.number, 1)));
      },
    );
  }

  Widget _numbered(int count, String Function(int) label, AyahRef Function(int) start, QuranRepository repo) {
    return ListView.builder(
      padding: const EdgeInsets.all(Space.md),
      itemCount: count,
      itemBuilder: (context, i) {
        final r = start(i + 1);
        final s = repo.surahs[r.surah - 1];
        return GlassCard(
          margin: const EdgeInsets.only(bottom: Space.xs),
          padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.sm),
          onTap: () => _open(r),
          child: Row(
            children: [
              _NumberBadge(i + 1),
              const SizedBox(width: Space.sm),
              Expanded(child: Text(label(i + 1), style: Theme.of(context).textTheme.titleSmall)),
              Text('${context.lang == 'ar' ? s.nameAr : s.nameTr} ${r.ayah}', style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        );
      },
    );
  }

  Widget _pages(QuranRepository repo) {
    return GridView.builder(
      padding: const EdgeInsets.all(Space.md),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 76,
        mainAxisSpacing: Space.xs,
        crossAxisSpacing: Space.xs,
      ),
      itemCount: repo.pageCount,
      itemBuilder: (context, i) => GlassCard(
        padding: EdgeInsets.zero,
        onTap: () => _open(repo.pageStart(i + 1)),
        child: Center(child: Text('${i + 1}', style: Theme.of(context).textTheme.titleSmall)),
      ),
    );
  }
}

class _TopCards extends StatelessWidget {
  const _TopCards({required this.repo, required this.onOpen});
  final QuranRepository repo;
  final void Function(AyahRef) onOpen;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final quran = context.watch<QuranController>();
    final wird = context.watch<WirdController>();
    final last = quran.lastRead;
    final t = Theme.of(context).textTheme;
    final c = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.md, Space.sm, Space.md, 0),
      child: Row(
        children: [
          Expanded(
            child: GlassCard(
              onTap: () => onOpen(last ?? const AyahRef(1, 1)),
              padding: const EdgeInsets.all(Space.sm),
              child: Row(
                children: [
                  Icon(Icons.menu_book_rounded, color: c.accent),
                  const SizedBox(width: Space.xs),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.continueReading, style: t.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                        Text(
                          last == null
                              ? l.noLastRead
                              : l.continueReadingAt(
                                  context.lang == 'ar' ? repo.surahs[last.surah - 1].nameAr : repo.surahs[last.surah - 1].nameTr,
                                  last.ayah),
                          style: t.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: Space.xs),
          GlassCard(
            onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const WirdScreen())),
            padding: const EdgeInsets.all(Space.xs),
            child: ProgressRing(
              value: wird.progress,
              size: 54,
              stroke: 5,
              child: Text('${(wird.progress * 100).round()}%', style: t.labelSmall),
            ),
          ),
        ],
      ),
    );
  }
}

class _SurahTile extends StatelessWidget {
  const _SurahTile({required this.surah, required this.onTap});
  final Surah surah;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final t = Theme.of(context).textTheme;
    final ar = context.lang == 'ar';
    return GlassCard(
      margin: const EdgeInsets.only(bottom: Space.xs),
      padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.sm),
      onTap: onTap,
      child: Row(
        children: [
          _NumberBadge(surah.number),
          const SizedBox(width: Space.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ar ? surah.nameAr : '${surah.nameTr} · ${surah.nameEn}', style: t.titleSmall),
                Text(l.surahInfo(surah.meccan ? l.meccan : l.medinan, surah.ayahCount), style: t.bodySmall),
              ],
            ),
          ),
          Text(surah.nameAr,
              textDirection: TextDirection.rtl,
              style: TextStyle(fontFamily: TypeScale.quran, fontSize: 22, color: AppColors.of(context).quranInk)),
        ],
      ),
    );
  }
}

class _NumberBadge extends StatelessWidget {
  const _NumberBadge(this.n);
  final int n;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return SizedBox.square(
      dimension: 40,
      child: CustomPaint(
        painter: AyahMarkerPainter(c.accent),
        child: Center(
          child: Text(context.lang == 'ar' ? Arabic.toArabicDigits(n) : '$n',
              style: Theme.of(context).textTheme.labelMedium),
        ),
      ),
    );
  }
}
