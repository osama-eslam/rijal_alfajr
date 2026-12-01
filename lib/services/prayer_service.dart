import 'package:adhan/adhan.dart' as adhan;

import '../core/utils/dates.dart';
import '../data/models/prayer.dart';
import '../data/models/settings.dart';

/// Offline prayer time calculation (adhan). Pure and unit tested.
class PrayerCalculator {
  PrayerCalculator({
    required this.lat,
    required this.lng,
    this.method = CalcMethodChoice.egyptian,
    this.hanafi = false,
    Map<Prayer, int>? adjustments,
    this.utcOffset,
  }) : adjustments = adjustments ?? const {};

  factory PrayerCalculator.fromSettings(AppSettings s) => PrayerCalculator(
        lat: s.location?.lat ?? 30.0444,
        lng: s.location?.lng ?? 31.2357,
        method: s.method,
        hanafi: s.hanafiAsr,
        adjustments: s.adjustments,
      );

  final double lat;
  final double lng;
  final CalcMethodChoice method;
  final bool hanafi;
  final Map<Prayer, int> adjustments;

  /// When set, times are returned as UTC shifted by this offset (tests).
  final Duration? utcOffset;

  adhan.CalculationParameters get _params {
    final m = switch (method) {
      CalcMethodChoice.egyptian => adhan.CalculationMethod.egyptian,
      CalcMethodChoice.ummAlQura => adhan.CalculationMethod.umm_al_qura,
      CalcMethodChoice.muslimWorldLeague => adhan.CalculationMethod.muslim_world_league,
      CalcMethodChoice.isna => adhan.CalculationMethod.north_america,
      CalcMethodChoice.karachi => adhan.CalculationMethod.karachi,
    };
    final p = m.getParameters();
    p.madhab = hanafi ? adhan.Madhab.hanafi : adhan.Madhab.shafi;
    int a(Prayer x) => (adjustments[x] ?? 0).clamp(-10, 10);
    p.adjustments.fajr = a(Prayer.fajr);
    p.adjustments.sunrise = a(Prayer.sunrise);
    p.adjustments.dhuhr = a(Prayer.dhuhr);
    p.adjustments.asr = a(Prayer.asr);
    p.adjustments.maghrib = a(Prayer.maghrib);
    p.adjustments.isha = a(Prayer.isha);
    return p;
  }

  DayTimes timesFor(DateTime date) {
    final d = Dates.dateOnly(date);
    final pt = adhan.PrayerTimes(
      adhan.Coordinates(lat, lng),
      adhan.DateComponents(d.year, d.month, d.day),
      _params,
      utcOffset: utcOffset,
    );
    DateTime t(DateTime x) => utcOffset == null ? x.toLocal() : x;
    return DayTimes(
      date: d,
      fajr: t(pt.fajr),
      sunrise: t(pt.sunrise),
      dhuhr: t(pt.dhuhr),
      asr: t(pt.asr),
      maghrib: t(pt.maghrib),
      isha: t(pt.isha),
    );
  }

  /// Next obligatory prayer (or sunrise) after [now], looking into tomorrow if needed.
  (Prayer, DateTime) next(DateTime now) {
    final today = timesFor(now);
    for (final p in Prayer.values) {
      if (today.of(p).isAfter(now)) return (p, today.of(p));
    }
    final tomorrow = timesFor(Dates.addDays(now, 1));
    return (Prayer.fajr, tomorrow.fajr);
  }
}
