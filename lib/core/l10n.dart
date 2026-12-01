import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../data/models/prayer.dart';
import '../data/ranks_achievements.dart';
import '../l10n/gen/app_localizations.dart';

export '../l10n/gen/app_localizations.dart';

extension L10nX on BuildContext {
  AppLocalizations get l => AppLocalizations.of(this);
  String get lang => Localizations.localeOf(this).languageCode;
}

extension AppLocalizationsX on AppLocalizations {
  String prayer(Prayer p) => switch (p) {
        Prayer.fajr => prayerFajr,
        Prayer.sunrise => prayerSunrise,
        Prayer.dhuhr => prayerDhuhr,
        Prayer.asr => prayerAsr,
        Prayer.maghrib => prayerMaghrib,
        Prayer.isha => prayerIsha,
      };

  String rank(Rank r) => switch (r.id) {
        'beginner' => rankBeginner,
        'guardian' => rankGuardian,
        'knight' => rankKnight,
        'man' => rankMan,
        'falcon' => rankFalcon,
        _ => rankSultan,
      };

  (String, String) achievement(String id) => switch (id) {
        'first' => (achFirstT, achFirstD),
        'week' => (achWeekT, achWeekD),
        'forty' => (achFortyT, achFortyD),
        'early' => (achEarlyT, achEarlyD),
        _ => (achComebackT, achComebackD),
      };
}

/// Date/time formatting. UI numbers use Latin digits everywhere for one
/// consistent, clear look (Quran ayah markers keep Arabic-Indic digits).
class Fmt {
  Fmt._();
  static final _ar = RegExp('[٠-٩]');
  static String latin(String s) => s.replaceAllMapped(_ar, (m) => '${m[0]!.codeUnitAt(0) - 0x0660}');
  static String time(DateTime t, String locale) => latin(DateFormat.jm(locale).format(t));
  static String date(DateTime t, String locale) => latin(DateFormat.yMMMMEEEEd(locale).format(t));
  static String shortDate(DateTime t, String locale) => latin(DateFormat.MMMd(locale).format(t));
  static String weekday(DateTime t, String locale) => latin(DateFormat.E(locale).format(t));
  static String monthYear(DateTime t, String locale) => latin(DateFormat.yMMMM(locale).format(t));
}
