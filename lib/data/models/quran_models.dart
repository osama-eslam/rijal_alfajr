class Surah {
  const Surah({
    required this.number,
    required this.ayahCount,
    required this.start,
    required this.nameAr,
    required this.nameTr,
    required this.nameEn,
    required this.meccan,
    required this.order,
  });

  final int number;
  final int ayahCount;
  final int start; // global index of ayah 1
  final String nameAr;
  final String nameTr;
  final String nameEn;
  final bool meccan;
  final int order;
}

/// A position in the mushaf.
class AyahRef {
  const AyahRef(this.surah, this.ayah);
  final int surah;
  final int ayah;

  @override
  bool operator ==(Object other) => other is AyahRef && other.surah == surah && other.ayah == ayah;
  @override
  int get hashCode => surah * 1000 + ayah;

  Map<String, dynamic> toJson() => {'s': surah, 'a': ayah};
  static AyahRef? fromJson(Object? j) =>
      j is Map ? AyahRef((j['s'] as num).toInt(), (j['a'] as num).toInt()) : null;
}

class Bookmark {
  const Bookmark({required this.ref, required this.createdAt, this.note = ''});
  final AyahRef ref;
  final DateTime createdAt;
  final String note;

  Map<String, dynamic> toJson() => {'r': ref.toJson(), 't': createdAt.toIso8601String(), 'n': note};
  factory Bookmark.fromJson(Map<String, dynamic> j) => Bookmark(
        ref: AyahRef.fromJson(j['r'])!,
        createdAt: DateTime.tryParse(j['t'] as String? ?? '') ?? DateTime.now(),
        note: j['n'] as String? ?? '',
      );
}

class SearchHit {
  const SearchHit(this.ref, this.text, this.matchedWords);
  final AyahRef ref;
  final String text;
  final Set<int> matchedWords; // indexes of words in text.split(' ')
}

/// Khatma plan: finish the 604 pages in [days] days starting [start].
class WirdPlan {
  const WirdPlan({
    required this.days,
    required this.start,
    this.completedDays = const {},
    this.reminderMinutes = 21 * 60,
    this.reminderOn = true,
  });

  final int days;
  final DateTime start;
  final Set<int> completedDays; // day indexes (0-based) marked done
  final int reminderMinutes; // minutes after midnight
  final bool reminderOn;

  WirdPlan copyWith({Set<int>? completedDays, int? reminderMinutes, bool? reminderOn}) => WirdPlan(
        days: days,
        start: start,
        completedDays: completedDays ?? this.completedDays,
        reminderMinutes: reminderMinutes ?? this.reminderMinutes,
        reminderOn: reminderOn ?? this.reminderOn,
      );

  Map<String, dynamic> toJson() => {
        'd': days,
        's': start.toIso8601String(),
        'c': completedDays.toList(),
        'r': reminderMinutes,
        'ro': reminderOn,
      };

  factory WirdPlan.fromJson(Map<String, dynamic> j) => WirdPlan(
        days: (j['d'] as num).toInt(),
        start: DateTime.parse(j['s'] as String),
        completedDays: ((j['c'] as List?) ?? const []).map((e) => (e as num).toInt()).toSet(),
        reminderMinutes: (j['r'] as num?)?.toInt() ?? 21 * 60,
        reminderOn: j['ro'] as bool? ?? true,
      );
}
