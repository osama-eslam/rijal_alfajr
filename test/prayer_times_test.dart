import 'package:flutter_test/flutter_test.dart';
import 'package:rijal_alfajr/data/models/prayer.dart';
import 'package:rijal_alfajr/data/models/settings.dart';
import 'package:rijal_alfajr/services/prayer_service.dart';

int mins(DateTime t) => t.hour * 60 + t.minute;
int hm(int h, int m) => h * 60 + m;

void main() {
  group('Prayer times (Egyptian General Authority of Survey)', () {
    final winter = DateTime(2026, 1, 15);
    final summer = DateTime(2026, 6, 21);

    PrayerCalculator calc(double lat, double lng, int offsetHours, [Map<Prayer, int>? adj]) => PrayerCalculator(
          lat: lat,
          lng: lng,
          method: CalcMethodChoice.egyptian,
          utcOffset: Duration(hours: offsetHours),
          adjustments: adj,
        );

    test('Cairo winter Fajr / Sunrise', () {
      final t = calc(30.0444, 31.2357, 2).timesFor(winter);
      expect(mins(t.fajr), inInclusiveRange(hm(5, 5), hm(5, 30)));
      expect(mins(t.sunrise), inInclusiveRange(hm(6, 40), hm(6, 58)));
      expect(t.sunrise.difference(t.fajr).inMinutes, inInclusiveRange(75, 100));
    });

    test('Alexandria winter Fajr / Sunrise (later than Cairo)', () {
      final cairo = calc(30.0444, 31.2357, 2).timesFor(winter);
      final alex = calc(31.2001, 29.9187, 2).timesFor(winter);
      expect(mins(alex.fajr), inInclusiveRange(hm(5, 15), hm(5, 40)));
      expect(mins(alex.sunrise), inInclusiveRange(hm(6, 50), hm(7, 10)));
      expect(mins(alex.sunrise), greaterThan(mins(cairo.sunrise)));
    });

    test('Cairo summer with DST (UTC+3)', () {
      final t = calc(30.0444, 31.2357, 3).timesFor(summer);
      expect(mins(t.fajr), inInclusiveRange(hm(3, 55), hm(4, 25)));
      expect(mins(t.sunrise), inInclusiveRange(hm(5, 45), hm(6, 5)));
    });

    test('manual adjustment shifts Fajr and is clamped to ±10 min', () {
      final base = calc(30.0444, 31.2357, 2).timesFor(winter);
      final plus3 = calc(30.0444, 31.2357, 2, {Prayer.fajr: 3}).timesFor(winter);
      final plus25 = calc(30.0444, 31.2357, 2, {Prayer.fajr: 25}).timesFor(winter);
      expect(plus3.fajr.difference(base.fajr).inMinutes, 3);
      expect(plus25.fajr.difference(base.fajr).inMinutes, 10);
      expect(plus25.sunrise, base.sunrise);
    });

    test('prayers are chronological; Umm Al-Qura isha = maghrib + 90', () {
      final t = calc(30.0444, 31.2357, 2).timesFor(winter);
      final list = [t.fajr, t.sunrise, t.dhuhr, t.asr, t.maghrib, t.isha];
      for (var i = 1; i < list.length; i++) {
        expect(list[i].isAfter(list[i - 1]), isTrue);
      }
      final uq = PrayerCalculator(lat: 21.4225, lng: 39.8262, method: CalcMethodChoice.ummAlQura, utcOffset: const Duration(hours: 3))
          .timesFor(winter);
      expect(uq.isha.difference(uq.maghrib).inMinutes, 90);
    });
  });
}
