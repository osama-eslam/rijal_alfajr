import 'models/prayer.dart';

/// RELIGIOUS CONTENT — must be reviewed by a qualified person before release.
/// Texts follow "Hisn al-Muslim" (Sa'id al-Qahtani) and the cited hadith
/// collections. Quranic items are NOT typed here: they are rendered from the
/// bundled Tanzil text by reference (surah/ayah range) to avoid any typo.

class Source {
  const Source(this.ar, this.en);
  final String ar;
  final String en;
  String of(String locale) => locale == 'ar' ? ar : en;
}

class QuranRange {
  const QuranRange(this.surah, this.from, this.to);
  final int surah;
  final int from;
  final int to;
}

class Dhikr {
  const Dhikr({
    required this.id,
    this.text,
    this.quran,
    required this.count,
    required this.source,
    this.countFajrMaghrib,
    this.onlyFor,
  }) : assert(text != null || quran != null);

  final String id;
  final String? text;
  final List<QuranRange>? quran;
  final int count;
  final int? countFajrMaghrib;
  final Set<Prayer>? onlyFor;
  final Source source;

  int countFor(Prayer? p) =>
      (p == Prayer.fajr || p == Prayer.maghrib) && countFajrMaghrib != null ? countFajrMaghrib! : count;
}

class AdhkarRepository {
  AdhkarRepository._();

  static const _muslim = Source('رواه مسلم', 'Narrated by Muslim');
  static const _bukhariMuslim = Source('متفق عليه (البخاري ومسلم)', 'Agreed upon (Al-Bukhari & Muslim)');
  static const _bukhari = Source('رواه البخاري', 'Narrated by Al-Bukhari');
  static const _abuDawudTirmidhi = Source('رواه أبو داود والترمذي', 'Narrated by Abu Dawud & At-Tirmidhi');
  static const _abuDawud = Source('رواه أبو داود', 'Narrated by Abu Dawud');
  static const _tirmidhi = Source('رواه الترمذي', 'Narrated by At-Tirmidhi');
  static const _hisn = ' — حصن المسلم';
  static const _hisnEn = ' — Hisn al-Muslim';

  static const _ikhlas = QuranRange(112, 1, 4);
  static const _falaq = QuranRange(113, 1, 5);
  static const _nas = QuranRange(114, 1, 6);
  static const _kursi = QuranRange(2, 255, 255);

  static const String tahlil =
      'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ';

  /// After every obligatory prayer.
  static const List<Dhikr> afterPrayer = [
    Dhikr(id: 'istighfar3', text: 'أَسْتَغْفِرُ اللَّهَ', count: 3, source: _muslim),
    Dhikr(
      id: 'salam',
      text: 'اللَّهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ، تَبَارَكْتَ يَا ذَا الْجَلَالِ وَالْإِكْرَامِ',
      count: 1,
      source: _muslim,
    ),
    Dhikr(
      id: 'tahlil_mani',
      text: '$tahlil، اللَّهُمَّ لَا مَانِعَ لِمَا أَعْطَيْتَ، وَلَا مُعْطِيَ لِمَا مَنَعْتَ، وَلَا يَنْفَعُ ذَا الْجَدِّ مِنْكَ الْجَدُّ',
      count: 1,
      source: _bukhariMuslim,
    ),
    Dhikr(
      id: 'tahlil_ibn_zubair',
      text: '$tahlil، لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ، لَا إِلَهَ إِلَّا اللَّهُ، وَلَا نَعْبُدُ إِلَّا إِيَّاهُ، '
          'لَهُ النِّعْمَةُ وَلَهُ الْفَضْلُ وَلَهُ الثَّنَاءُ الْحَسَنُ، لَا إِلَهَ إِلَّا اللَّهُ مُخْلِصِينَ لَهُ الدِّينَ وَلَوْ كَرِهَ الْكَافِرُونَ',
      count: 1,
      source: _muslim,
    ),
    Dhikr(id: 'tasbih33', text: 'سُبْحَانَ اللَّهِ', count: 33, source: _muslim),
    Dhikr(id: 'tahmid33', text: 'الْحَمْدُ لِلَّهِ', count: 33, source: _muslim),
    Dhikr(id: 'takbir34', text: 'اللَّهُ أَكْبَرُ', count: 34, source: _muslim),
    Dhikr(
      id: 'kursi',
      quran: [_kursi],
      count: 1,
      source: Source('رواه النسائي في عمل اليوم والليلة', 'Narrated by An-Nasa\'i (\'Amal al-Yawm wal-Laylah)'),
    ),
    Dhikr(id: 'ikhlas', quran: [_ikhlas], count: 1, countFajrMaghrib: 3, source: _abuDawudTirmidhi),
    Dhikr(id: 'falaq', quran: [_falaq], count: 1, countFajrMaghrib: 3, source: _abuDawudTirmidhi),
    Dhikr(id: 'nas', quran: [_nas], count: 1, countFajrMaghrib: 3, source: _abuDawudTirmidhi),
    Dhikr(
      id: 'tahlil10',
      text: 'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، يُحْيِي وَيُمِيتُ، وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
      count: 10,
      onlyFor: {Prayer.fajr, Prayer.maghrib},
      source: _tirmidhi,
    ),
    Dhikr(
      id: 'ilm_nafi',
      text: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ عِلْمًا نَافِعًا، وَرِزْقًا طَيِّبًا، وَعَمَلًا مُتَقَبَّلًا',
      count: 1,
      onlyFor: {Prayer.fajr},
      source: Source('رواه ابن ماجه', 'Narrated by Ibn Majah'),
    ),
  ];

  static List<Dhikr> forPrayer(Prayer p) =>
      afterPrayer.where((d) => d.onlyFor == null || d.onlyFor!.contains(p)).toList();

  static List<Dhikr> _sabahMasa(bool morning) => [
        const Dhikr(id: 'm_kursi', quran: [_kursi], count: 1, source: Source('رواه الحاكم', 'Narrated by Al-Hakim')),
        const Dhikr(id: 'm_ikhlas', quran: [_ikhlas], count: 3, source: _abuDawudTirmidhi),
        const Dhikr(id: 'm_falaq', quran: [_falaq], count: 3, source: _abuDawudTirmidhi),
        const Dhikr(id: 'm_nas', quran: [_nas], count: 3, source: _abuDawudTirmidhi),
        Dhikr(
          id: 'm_mulk',
          text: morning
              ? 'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، $tahlil، رَبِّ أَسْأَلُكَ خَيْرَ مَا فِي هَذَا الْيَوْمِ وَخَيْرَ مَا بَعْدَهُ، '
                  'وَأَعُوذُ بِكَ مِنْ شَرِّ مَا فِي هَذَا الْيَوْمِ وَشَرِّ مَا بَعْدَهُ، رَبِّ أَعُوذُ بِكَ مِنَ الْكَسَلِ وَسُوءِ الْكِبَرِ، '
                  'رَبِّ أَعُوذُ بِكَ مِنْ عَذَابٍ فِي النَّارِ وَعَذَابٍ فِي الْقَبْرِ'
              : 'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، $tahlil، رَبِّ أَسْأَلُكَ خَيْرَ مَا فِي هَذِهِ اللَّيْلَةِ وَخَيْرَ مَا بَعْدَهَا، '
                  'وَأَعُوذُ بِكَ مِنْ شَرِّ مَا فِي هَذِهِ اللَّيْلَةِ وَشَرِّ مَا بَعْدَهَا، رَبِّ أَعُوذُ بِكَ مِنَ الْكَسَلِ وَسُوءِ الْكِبَرِ، '
                  'رَبِّ أَعُوذُ بِكَ مِنْ عَذَابٍ فِي النَّارِ وَعَذَابٍ فِي الْقَبْرِ',
          count: 1,
          source: _muslim,
        ),
        Dhikr(
          id: 'm_bika',
          text: morning
              ? 'اللَّهُمَّ بِكَ أَصْبَحْنَا، وَبِكَ أَمْسَيْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ النُّشُورُ'
              : 'اللَّهُمَّ بِكَ أَمْسَيْنَا، وَبِكَ أَصْبَحْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ الْمَصِيرُ',
          count: 1,
          source: _tirmidhi,
        ),
        const Dhikr(
          id: 'm_sayyid',
          text: 'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، '
              'أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ بِذَنْبِي فَاغْفِرْ لِي، فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ',
          count: 1,
          source: _bukhari,
        ),
        const Dhikr(
          id: 'm_afini',
          text: 'اللَّهُمَّ عَافِنِي فِي بَدَنِي، اللَّهُمَّ عَافِنِي فِي سَمْعِي، اللَّهُمَّ عَافِنِي فِي بَصَرِي، لَا إِلَهَ إِلَّا أَنْتَ. '
              'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْكُفْرِ وَالْفَقْرِ، وَأَعُوذُ بِكَ مِنْ عَذَابِ الْقَبْرِ، لَا إِلَهَ إِلَّا أَنْتَ',
          count: 3,
          source: _abuDawud,
        ),
        const Dhikr(
          id: 'm_hasbi',
          text: 'حَسْبِيَ اللَّهُ لَا إِلَهَ إِلَّا هُوَ، عَلَيْهِ تَوَكَّلْتُ، وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ',
          count: 7,
          source: _abuDawud,
        ),
        const Dhikr(
          id: 'm_bismillah',
          text: 'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ، وَهُوَ السَّمِيعُ الْعَلِيمُ',
          count: 3,
          source: _abuDawudTirmidhi,
        ),
        const Dhikr(
          id: 'm_raditu',
          text: 'رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ نَبِيًّا',
          count: 3,
          source: Source('رواه أبو داود والترمذي وأحمد', 'Narrated by Abu Dawud, At-Tirmidhi & Ahmad'),
        ),
        const Dhikr(
          id: 'm_hayy',
          text: 'يَا حَيُّ يَا قَيُّومُ بِرَحْمَتِكَ أَسْتَغِيثُ، أَصْلِحْ لِي شَأْنِي كُلَّهُ، وَلَا تَكِلْنِي إِلَى نَفْسِي طَرْفَةَ عَيْنٍ',
          count: 1,
          source: Source('رواه الحاكم', 'Narrated by Al-Hakim'),
        ),
        if (morning)
          const Dhikr(
            id: 'm_adada',
            text: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، عَدَدَ خَلْقِهِ، وَرِضَا نَفْسِهِ، وَزِنَةَ عَرْشِهِ، وَمِدَادَ كَلِمَاتِهِ',
            count: 3,
            source: _muslim,
          ),
        if (!morning)
          const Dhikr(
            id: 'm_kalimat',
            text: 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ',
            count: 3,
            source: _muslim,
          ),
        const Dhikr(id: 'm_subhan100', text: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ', count: 100, source: _muslim),
        const Dhikr(id: 'm_tahlil100', text: tahlil, count: 100, source: _bukhariMuslim),
        const Dhikr(id: 'm_istighfar100', text: 'أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْهِ', count: 100, source: _bukhariMuslim),
      ];

  static List<Dhikr> get morning => _sabahMasa(true);
  static List<Dhikr> get evening => _sabahMasa(false);

  static String hisnSuffix(String locale) => locale == 'ar' ? _hisn : _hisnEn;

  /// Waking dua (Fajr alarm screen) and its phrases for the "tap in order" stop challenge.
  static const List<String> wakeDuaPhrases = ['الْحَمْدُ لِلَّهِ', 'الَّذِي أَحْيَانَا', 'بَعْدَ مَا أَمَاتَنَا', 'وَإِلَيْهِ النُّشُورُ'];
  static final String wakeDua = wakeDuaPhrases.join(' ');
  static const Source wakeDuaSource = _bukhari;
}

/// {إِنَّ ٱلصَّلَوٰةَ كَانَتْ عَلَى ٱلْمُؤْمِنِينَ كِتَٰبًا مَّوْقُوتًا} — the closing words of
/// An-Nisa 4:103, copied verbatim from the bundled Tanzil text (verified by a test).
class PrayerAyah {
  PrayerAyah._();
  static const String text = 'إِنَّ ٱلصَّلَوٰةَ كَانَتْ عَلَى ٱلْمُؤْمِنِينَ كِتَٰبًا مَّوْقُوتًا';
  static const Source source = Source('النساء ٤:١٠٣', 'An-Nisa 4:103');
}

/// Home "Hadith/Ayah of the day" — ONLY these texts, verbatim, with source.
class DailyMessages {
  DailyMessages._();

  static const List<(String, Source)> items = [
    ('«من صلى الصبح فهو في ذمة الله»', Source('رواه مسلم', 'Muslim')),
    ('«ركعتا الفجر خير من الدنيا وما فيها»', Source('رواه مسلم', 'Muslim')),
    (
      '«من صلى العشاء في جماعة فكأنما قام نصف الليل، ومن صلى الصبح في جماعة فكأنما صلى الليل كله»',
      Source('رواه مسلم', 'Muslim')
    ),
    (
      '«أثقل الصلاة على المنافقين صلاة العشاء وصلاة الفجر، ولو يعلمون ما فيهما لأتوهما ولو حبوًا»',
      Source('متفق عليه (البخاري ومسلم)', 'Bukhari & Muslim')
    ),
    (
      '«لو يعلمون ما في النداء والصف الأول ثم لم يجدوا إلا أن يستهموا عليه لاستهموا»',
      Source('متفق عليه (البخاري ومسلم)', 'Bukhari & Muslim')
    ),
    ('{وَقُرْآنَ الْفَجْرِ ۖ إِنَّ قُرْآنَ الْفَجْرِ كَانَ مَشْهُودًا}', Source('الإسراء ١٧:٧٨', 'Al-Isra 17:78')),
  ];

  static (String, Source) forDate(DateTime d) =>
      items[DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/ 86400000 % items.length];
}
