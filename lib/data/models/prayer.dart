enum Prayer { fajr, sunrise, dhuhr, asr, maghrib, isha }

extension PrayerX on Prayer {
  /// Index used in alarm ids (1..6).
  int get code => index + 1;
  bool get isObligatory => this != Prayer.sunrise;
  static const obligatory = [Prayer.fajr, Prayer.dhuhr, Prayer.asr, Prayer.maghrib, Prayer.isha];
  static const alarmable = [Prayer.fajr, Prayer.asr, Prayer.maghrib];
}

class DayTimes {
  const DayTimes({
    required this.date,
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
  });

  final DateTime date;
  final DateTime fajr;
  final DateTime sunrise;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;

  DateTime of(Prayer p) => switch (p) {
        Prayer.fajr => fajr,
        Prayer.sunrise => sunrise,
        Prayer.dhuhr => dhuhr,
        Prayer.asr => asr,
        Prayer.maghrib => maghrib,
        Prayer.isha => isha,
      };

  /// Prayer currently "in time" (last one whose time has passed), or null before Fajr.
  Prayer? currentAt(DateTime now) {
    Prayer? cur;
    for (final p in Prayer.values) {
      if (!now.isBefore(of(p))) cur = p;
    }
    return cur;
  }
}

/// Status of one prayer on one day.
/// `missed` is stored explicitly when the user marks ✗ (index kept last for storage).
enum PrayerStatus { none, onTime, late, missed }

enum FajrPlace { mosque, home }

class PrayerEntry {
  const PrayerEntry({
    this.status = PrayerStatus.none,
    this.congregation = false,
    this.place,
    this.at,
    this.manual = false,
    this.early = false,
  });

  final PrayerStatus status;
  final bool congregation;
  final FajrPlace? place; // Fajr only
  final DateTime? at;
  final bool manual;
  final bool early; // checked in within the first minutes after adhan

  bool get prayed => status == PrayerStatus.onTime || status == PrayerStatus.late;
  bool get missed => status == PrayerStatus.missed;

  /// Counts toward the Fajr mosque streak: at the mosque, inside the window.
  bool get mosqueOnTime => place == FajrPlace.mosque && status == PrayerStatus.onTime;

  PrayerEntry copyWith({PrayerStatus? status, bool? congregation, FajrPlace? place, DateTime? at, bool? manual}) =>
      PrayerEntry(
        status: status ?? this.status,
        congregation: congregation ?? this.congregation,
        place: place ?? this.place,
        at: at ?? this.at,
        manual: manual ?? this.manual,
        early: early,
      );

  Map<String, dynamic> toJson() => {
        's': status.index,
        if (congregation) 'c': true,
        if (place != null) 'p': place!.index,
        if (at != null) 't': at!.toIso8601String(),
        if (manual) 'm': true,
        if (early) 'e': true,
      };

  factory PrayerEntry.fromJson(Map<String, dynamic> j) => PrayerEntry(
        status: PrayerStatus.values[(j['s'] as num?)?.toInt() ?? 0],
        congregation: j['c'] as bool? ?? false,
        place: j['p'] == null ? null : FajrPlace.values[(j['p'] as num).toInt()],
        at: j['t'] == null ? null : DateTime.tryParse(j['t'] as String),
        manual: j['m'] as bool? ?? false,
        early: j['e'] as bool? ?? false,
      );
}

/// All prayer entries of one calendar day.
class DayLog {
  DayLog([Map<Prayer, PrayerEntry>? entries]) : entries = entries ?? {};
  final Map<Prayer, PrayerEntry> entries;

  PrayerEntry of(Prayer p) => entries[p] ?? const PrayerEntry();
  int get prayedCount => PrayerX.obligatory.where((p) => of(p).prayed).length;

  Map<String, dynamic> toJson() => {for (final e in entries.entries) e.key.name: e.value.toJson()};

  factory DayLog.fromJson(Map<String, dynamic> j) {
    final m = <Prayer, PrayerEntry>{};
    j.forEach((k, v) {
      final p = Prayer.values.where((e) => e.name == k);
      if (p.isNotEmpty) m[p.first] = PrayerEntry.fromJson(Map<String, dynamic>.from(v as Map));
    });
    return DayLog(m);
  }
}
