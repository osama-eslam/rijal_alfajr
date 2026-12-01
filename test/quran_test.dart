import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rijal_alfajr/core/utils/arabic.dart';
import 'package:rijal_alfajr/data/adhkar_repository.dart';
import 'package:rijal_alfajr/data/models/prayer.dart';
import 'package:rijal_alfajr/data/models/quran_models.dart';
import 'package:rijal_alfajr/data/quran_repository.dart';

void main() {
  late QuranRepository repo;

  setUpAll(() {
    repo = QuranRepository.parse(
      File('assets/quran/quran_uthmani.txt').readAsStringSync(),
      File('assets/quran/quran_meta.json').readAsStringSync(),
    );
  });

  group('Quran data integrity (Tanzil)', () {
    test('114 surahs, 6236 ayahs, 30 juz, 60 hizb, 604 pages, 15 sajdas', () {
      expect(repo.surahs.length, 114);
      expect(repo.texts.length, 6236);
      expect(repo.surahs.fold<int>(0, (s, e) => s + e.ayahCount), 6236);
      expect(repo.juzCount, 30);
      expect(repo.hizbCount, 60);
      expect(repo.pageCount, 604);
      expect(repo.sajdaCount, 15);
    });

    test('known ayah counts', () {
      const known = {1: 7, 2: 286, 3: 200, 9: 129, 18: 110, 36: 83, 55: 78, 67: 30, 103: 3, 108: 3, 112: 4, 114: 6};
      known.forEach((s, n) => expect(repo.surahs[s - 1].ayahCount, n, reason: 'surah $s'));
      expect(repo.surahs[1].meccan, isFalse);
      expect(repo.surahs[0].meccan, isTrue);
    });

    test('mushaf mapping: pages, juz, hizb', () {
      expect(repo.pageStart(1), const AyahRef(1, 1));
      expect(repo.pageStart(2), const AyahRef(2, 1));
      expect(repo.pageOf(const AyahRef(114, 6)), 604);
      expect(repo.juzStart(2), const AyahRef(2, 142));
      expect(repo.juzStart(30), const AyahRef(78, 1));
      expect(repo.juzOf(const AyahRef(2, 255)), 3);
      expect(repo.hizbStart(1), const AyahRef(1, 1));
      expect(repo.hizbOf(const AyahRef(114, 1)), 60);
      final all = [for (var p = 1; p <= 604; p++) ...repo.ayahsOnPage(p)];
      expect(all.length, 6236);
    });

    test('sajda marks and bismillah display handling', () {
      expect(repo.isSajda(const AyahRef(7, 206)), isTrue);
      expect(repo.isSajda(const AyahRef(96, 19)), isTrue);
      expect(repo.isSajda(const AyahRef(1, 1)), isFalse);
      expect(repo.displayText(const AyahRef(1, 1)), repo.text(const AyahRef(1, 1)));
      expect(repo.displayText(const AyahRef(9, 1)), repo.text(const AyahRef(9, 1)));
      expect(repo.text(const AyahRef(2, 1)).length, greaterThan(repo.displayText(const AyahRef(2, 1)).length));
      expect(repo.displayText(const AyahRef(97, 1)).split(' ').length, repo.text(const AyahRef(97, 1)).split(' ').length - 4);
    });

    test('search finds ayahs regardless of tashkeel / Uthmani spelling', () {
      final hits = repo.search('الحمد لله رب العالمين');
      expect(hits.any((h) => h.ref == const AyahRef(1, 2)), isTrue);
      expect(hits.firstWhere((h) => h.ref == const AyahRef(1, 2)).matchedWords, isNotEmpty);
      expect(repo.search('قرآن الفجر').any((h) => h.ref == const AyahRef(17, 78)), isTrue);
      expect(repo.searchSurah('الكهف').single.number, 18);
      expect(repo.searchSurah('18').single.number, 18);
      expect(repo.searchSurah('seen').map((s) => s.number), contains(36));
    });

    test('prayer ayah and waking dua are verbatim', () {
      expect(repo.text(const AyahRef(4, 103)).endsWith(PrayerAyah.text), isTrue);
      expect(AdhkarRepository.wakeDua, 'الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا وَإِلَيْهِ النُّشُورُ');
    });

    test('adhkar Quran references resolve inside the bundled text', () {
      for (final list in [AdhkarRepository.afterPrayer, AdhkarRepository.morning, AdhkarRepository.evening]) {
        for (final d in list.where((d) => d.quran != null)) {
          for (final r in d.quran!) {
            expect(r.to, lessThanOrEqualTo(repo.surahs[r.surah - 1].ayahCount));
          }
        }
      }
      expect(AdhkarRepository.forPrayer(Prayer.fajr).firstWhere((d) => d.id == 'ikhlas').countFor(Prayer.fajr), 3);
      expect(AdhkarRepository.forPrayer(Prayer.dhuhr).firstWhere((d) => d.id == 'ikhlas').countFor(Prayer.dhuhr), 1);
      expect(AdhkarRepository.forPrayer(Prayer.dhuhr).any((d) => d.id == 'tahlil10'), isFalse);
    });
  });

  group('Arabic normalization', () {
    test('removes tashkeel and unifies letters', () {
      expect(Arabic.normalize('ٱلْحَمْدُ لِلَّهِ'), 'الحمد لله');
      expect(Arabic.normalize('إِيَّاكَ'), 'اياك');
      expect(Arabic.normalize('أَحَدٌ'), 'احد');
      expect(Arabic.normalize('ٱلْعَٰلَمِينَ'), 'العالمين');
      expect(Arabic.normalize('مدرسة'), Arabic.normalize('مدرسه'));
      expect(Arabic.normalize('مُوسَىٰ'), Arabic.normalize('موسيا'));
      expect(Arabic.normalize('سُئِلَ'), 'سيل');
      expect(Arabic.normalize('مُؤْمِن'), 'مومن');
      expect(Arabic.normalize('ـــالله'), 'الله');
    });
    test('arabic digits', () {
      expect(Arabic.toArabicDigits(286), '٢٨٦');
    });
  });
}
