import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/design_system/components.dart';
import '../../core/design_system/tokens.dart';
import '../../core/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../state/app_state.dart';
import 'quran_reader_screen.dart';

class BookmarksScreen extends StatelessWidget {
  const BookmarksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final quran = context.watch<QuranController>();
    final repo = quran.repo;
    return Scaffold(
      appBar: AppBar(title: Text(l.bookmarks)),
      body: quran.bookmarks.isEmpty || repo == null
          ? EmptyState(icon: Icons.bookmark_border_rounded, message: l.noBookmarks)
          : ListView.builder(
              padding: const EdgeInsets.all(Space.md),
              itemCount: quran.bookmarks.length,
              itemBuilder: (context, i) {
                final b = quran.bookmarks[i];
                final s = repo.surahs[b.ref.surah - 1];
                return Dismissible(
                  key: ValueKey('${b.ref.surah}:${b.ref.ayah}'),
                  onDismissed: (_) => quran.removeBookmark(b.ref),
                  child: GlassCard(
                    margin: const EdgeInsets.only(bottom: Space.xs),
                    onTap: () => Navigator.push(
                        context, MaterialPageRoute<void>(builder: (_) => QuranReaderScreen(initial: b.ref))),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.bookmark_rounded, color: AppColors.of(context).accent),
                            const SizedBox(width: Space.xs),
                            Expanded(
                              child: Text(l.ayahRef(context.lang == 'ar' ? s.nameAr : s.nameTr, b.ref.ayah),
                                  style: Theme.of(context).textTheme.titleSmall),
                            ),
                            Text(Fmt.shortDate(b.createdAt, context.lang), style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                        Text(repo.text(b.ref),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textDirection: TextDirection.rtl,
                            style: TextStyle(fontFamily: TypeScale.quran, fontSize: 18, color: AppColors.of(context).quranInk)),
                        if (b.note.isNotEmpty) Text(b.note, style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
