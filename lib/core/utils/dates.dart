/// Calendar-safe date helpers (DST-safe: we never add Duration(hours: 24)).
class Dates {
  Dates._();

  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static DateTime addDays(DateTime d, int days) => DateTime(d.year, d.month, d.day + days);

  static String key(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static DateTime parseKey(String k) {
    final p = k.split('-');
    return DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
  }

  /// Whole calendar days between two dates (b - a), DST safe.
  static int daysBetween(DateTime a, DateTime b) =>
      DateTime.utc(b.year, b.month, b.day).difference(DateTime.utc(a.year, a.month, a.day)).inDays;

  static final DateTime _epoch = DateTime(2024, 1, 1);

  /// Stable day index used to build alarm ids.
  static int dayIndex(DateTime d) => daysBetween(_epoch, d);

  static String two(int n) => n.toString().padLeft(2, '0');

  static String countdown(Duration d) {
    if (d.isNegative) d = Duration.zero;
    return '${two(d.inHours)}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}';
  }
}
