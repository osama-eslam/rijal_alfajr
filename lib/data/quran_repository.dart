import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../core/utils/arabic.dart';
import 'models/quran_models.dart';

/// Bundled Tanzil Uthmani text + metadata. The text is used verbatim; the only
/// display-time change is moving the opening Bismillah of a surah into its header.
class QuranRepository {
  QuranRepository._(this.texts, this.surahs, this._juz, this._quarters, this._pages, this._sajdas);

  static const int totalAyahs = 6236;
  static const int totalPages = 604;

  final List<String> texts;
  final List<Surah> surahs;
  final List<int> _juz; // global index of juz starts
  final List<int> _quarters; // 240
  final List<int> _pages; // 604
  final Map<int, String> _sajdas; // global index -> type
  final Map<String, List<String>> _layers = {};
  List<String>? _normalized;

  int get juzCount => _juz.length;
  int get hizbCount => _quarters.length ~/ 4;
  int get pageCount => _pages.length;
  int get sajdaCount => _sajdas.length;

  static Future<QuranRepository> load() async {
    final text = await rootBundle.loadString('assets/quran/quran_uthmani.txt');
    final meta = await rootBundle.loadString('assets/quran/quran_meta.json');
    return compute(_parse, [text, meta]);
  }

  /// Visible for tests (load from files directly).
  static QuranRepository parse(String text, String meta) => _parse([text, meta]);

  static QuranRepository _parse(List<String> args) {
    final texts = <String>[];
    for (final line in const LineSplitter().convert(args[0])) {
      if (line.isEmpty || line.startsWith('#')) continue;
      final i1 = line.indexOf('|');
      final i2 = line.indexOf('|', i1 + 1);
      texts.add(line.substring(i2 + 1));
    }
    final m = jsonDecode(args[1]) as Map<String, dynamic>;
    final surahs = <Surah>[];
    var n = 1;
    for (final s in (m['suras'] as List)) {
      final l = s as List;
      surahs.add(Surah(
        number: n++,
        ayahCount: l[0] as int,
        start: l[1] as int,
        nameAr: l[2] as String,
        nameTr: l[3] as String,
        nameEn: l[4] as String,
        meccan: l[5] == 'M',
        order: l[6] as int,
      ));
    }
    int g(List p) => surahs[(p[0] as int) - 1].start + (p[1] as int) - 1;
    List<int> starts(String key) => (m[key] as List).map((e) => g(e as List)).toList();
    final sajdas = <int, String>{for (final s in (m['sajdas'] as List)) g(s as List): s[2] as String};
    return QuranRepository._(texts, surahs, starts('juzs'), starts('quarters'), starts('pages'), sajdas);
  }

  // ---------------------------------------------------------------- refs
  int globalIndex(AyahRef r) => surahs[r.surah - 1].start + r.ayah - 1;

  AyahRef refAt(int global) {
    var lo = 0, hi = surahs.length - 1;
    while (lo < hi) {
      final mid = (lo + hi + 1) >> 1;
      if (surahs[mid].start <= global) {
        lo = mid;
      } else {
        hi = mid - 1;
      }
    }
    return AyahRef(lo + 1, global - surahs[lo].start + 1);
  }

  static int _bucket(List<int> starts, int global) {
    var lo = 0, hi = starts.length - 1;
    while (lo < hi) {
      final mid = (lo + hi + 1) >> 1;
      if (starts[mid] <= global) {
        lo = mid;
      } else {
        hi = mid - 1;
      }
    }
    return lo + 1;
  }

  int pageOf(AyahRef r) => _bucket(_pages, globalIndex(r));
  int juzOf(AyahRef r) => _bucket(_juz, globalIndex(r));
  int quarterOf(AyahRef r) => _bucket(_quarters, globalIndex(r));
  int hizbOf(AyahRef r) => (quarterOf(r) - 1) ~/ 4 + 1;

  AyahRef pageStart(int page) => refAt(_pages[page - 1]);
  AyahRef juzStart(int juz) => refAt(_juz[juz - 1]);
  AyahRef hizbStart(int hizb) => refAt(_quarters[(hizb - 1) * 4]);
  AyahRef quarterStart(int q) => refAt(_quarters[q - 1]);

  List<AyahRef> ayahsOnPage(int page) {
    final s = _pages[page - 1];
    final e = page < _pages.length ? _pages[page] : totalAyahs;
    return [for (var i = s; i < e; i++) refAt(i)];
  }

  bool isSajda(AyahRef r) => _sajdas.containsKey(globalIndex(r));

  String text(AyahRef r) => texts[globalIndex(r)];

  /// Ayah text for display: for ayah 1 of every surah except Al-Fatiha and
  /// At-Tawbah the leading Bismillah (4 words) is shown in the surah header instead.
  String displayText(AyahRef r) {
    final t = text(r);
    if (r.ayah != 1 || r.surah == 1 || r.surah == 9) return t;
    final words = t.split(' ');
    return words.length > 4 ? words.sublist(4).join(' ') : t;
  }

  String get bismillah => texts[0];

  // ---------------------------------------------------------------- search
  List<SearchHit> search(String query, {int limit = 300}) {
    final q = Arabic.normalize(query);
    if (q.length < 2) return const [];
    final norm = _normalized ??= texts.map(Arabic.normalize).toList();
    final tokens = q.split(' ');
    final hits = <SearchHit>[];
    for (var i = 0; i < norm.length && hits.length < limit; i++) {
      if (!norm[i].contains(q)) continue;
      final words = texts[i].split(' ');
      final matched = <int>{};
      for (var w = 0; w < words.length; w++) {
        final nw = Arabic.normalize(words[w]);
        if (nw.isNotEmpty && tokens.any((t) => nw.contains(t) || t.contains(nw) && nw.length > 2)) matched.add(w);
      }
      hits.add(SearchHit(refAt(i), texts[i], matched));
    }
    return hits;
  }

  /// Surah search by number or (normalized) Arabic / English name.
  List<Surah> searchSurah(String q) {
    final t = q.trim();
    if (t.isEmpty) return surahs;
    final num = int.tryParse(t);
    if (num != null) return surahs.where((s) => s.number == num).toList();
    final nq = Arabic.normalize(t);
    return surahs
        .where((s) =>
            Arabic.normalize(s.nameAr).contains(nq) ||
            s.nameTr.toLowerCase().contains(t.toLowerCase()) ||
            s.nameEn.toLowerCase().contains(t.toLowerCase()))
        .toList();
  }

  // ---------------------------------------------------------------- layers
  /// Optional layers: 'en_sahih' (Sahih International) and 'ar_muyassar' (Al-Muyassar).
  Future<List<String>> layer(String id) async {
    final cached = _layers[id];
    if (cached != null) return cached;
    final raw = await rootBundle.loadString('assets/quran/$id.txt');
    final parsed = await compute(_parseLayer, raw);
    _layers[id] = parsed;
    return parsed;
  }

  static List<String> _parseLayer(String raw) {
    final out = <String>[];
    for (final line in const LineSplitter().convert(raw)) {
      if (line.isEmpty || line.startsWith('#')) continue;
      final i1 = line.indexOf('|');
      final i2 = line.indexOf('|', i1 + 1);
      out.add(line.substring(i2 + 1));
    }
    return out;
  }
}
