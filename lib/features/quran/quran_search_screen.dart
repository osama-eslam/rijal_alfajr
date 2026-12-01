import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/design_system/components.dart';
import '../../core/design_system/tokens.dart';
import '../../core/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/quran_models.dart';
import '../../state/app_state.dart';
import 'quran_reader_screen.dart';

/// Normalized Arabic search (ignores tashkeel / hamza forms) with highlighted words.
class QuranSearchScreen extends StatefulWidget {
  const QuranSearchScreen({super.key});

  @override
  State<QuranSearchScreen> createState() => _QuranSearchScreenState();
}

class _QuranSearchScreenState extends State<QuranSearchScreen> {
  Timer? _debounce;
  List<SearchHit> _hits = const [];
  String _q = '';

  void _onChanged(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      final repo = context.read<QuranController>().repo;
      if (repo == null) return;
      setState(() {
        _q = v;
        _hits = repo.search(v);
      });
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final repo = context.watch<QuranController>().repo!;
    final c = AppColors.of(context);
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          autofocus: true,
          onChanged: _onChanged,
          textDirection: TextDirection.rtl,
          decoration: InputDecoration(hintText: l.searchHint, border: InputBorder.none),
        ),
      ),
      body: _q.trim().length < 2
          ? EmptyState(icon: Icons.manage_search_rounded, message: l.searchHint)
          : _hits.isEmpty
              ? EmptyState(icon: Icons.search_off_rounded, message: l.searchEmpty)
              : ListView.builder(
                  padding: const EdgeInsets.all(Space.md),
                  itemCount: _hits.length + 1,
                  itemBuilder: (context, i) {
                    if (i == 0) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: Space.sm),
                        child: Text(l.searchResults(_hits.length), style: Theme.of(context).textTheme.titleSmall),
                      );
                    }
                    final h = _hits[i - 1];
                    final s = repo.surahs[h.ref.surah - 1];
                    final words = h.text.split(' ');
                    return GlassCard(
                      margin: const EdgeInsets.only(bottom: Space.xs),
                      onTap: () => Navigator.push(
                          context, MaterialPageRoute<void>(builder: (_) => QuranReaderScreen(initial: h.ref))),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(l.ayahRef(context.lang == 'ar' ? s.nameAr : s.nameTr, h.ref.ayah),
                              style: Theme.of(context).textTheme.labelMedium?.copyWith(color: c.accent)),
                          Text.rich(
                            TextSpan(children: [
                              for (var w = 0; w < words.length; w++)
                                TextSpan(
                                  text: '${words[w]} ',
                                  style: h.matchedWords.contains(w)
                                      ? TextStyle(backgroundColor: Palette.gold.withValues(alpha: 0.35), color: c.quranInk)
                                      : null,
                                ),
                            ]),
                            textDirection: TextDirection.rtl,
                            style: TextStyle(fontFamily: TypeScale.quran, fontSize: 20, height: 1.9, color: c.quranInk),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}
