import 'package:material_ui/material_ui.dart';

/// Design tokens: spacing, radii, elevation, colors, gradients, typography scale.
class Space {
  Space._();
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

class Radii {
  Radii._();
  static const double sm = 12;
  static const double md = 18;
  static const double lg = 28;
  static const double xl = 36;
  static BorderRadius get card => BorderRadius.circular(lg);
  static BorderRadius get chip => BorderRadius.circular(md);
  static BorderRadius get pill => BorderRadius.circular(100);
}

class Elev {
  Elev._();
  static List<BoxShadow> soft(Color c) => [
        BoxShadow(color: c.withValues(alpha: 0.16), blurRadius: 28, offset: const Offset(0, 12)),
      ];
  static List<BoxShadow> glow(Color c, [double strength = 0.45]) => [
        BoxShadow(color: c.withValues(alpha: strength), blurRadius: 30, spreadRadius: 1),
      ];
}

class Palette {
  Palette._();
  static const navy = Color(0xFF0B1E3F);
  static const navyDeep = Color(0xFF060E22);
  static const night = Color(0xFF040A18);
  static const indigo = Color(0xFF2B2A66);
  static const violet = Color(0xFF4B3A86);
  static const gold = Color(0xFFF2B84B);
  static const goldSoft = Color(0xFFF7D48D);
  static const goldDeep = Color(0xFFC98A12);
  static const sunrise = Color(0xFFFF9A5A);
  static const rose = Color(0xFFE77B7B);
  static const sky = Color(0xFF6FA8DC);
  static const mint = Color(0xFF59C3A3);
  static const paper = Color(0xFFFBF8F1);
  static const sepiaBg = Color(0xFFF4ECD8);
  static const sepiaInk = Color(0xFF5B4636);
  static const ink = Color(0xFF13203B);

  static const goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFE3A3), gold, sunrise],
  );

  /// Dawn card gradient (night → violet → rose → sunrise).
  static const dawnGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF131C47), Color(0xFF3B2F78), Color(0xFF9A4F7E), Color(0xFFF08A5D)],
    stops: [0, 0.45, 0.8, 1],
  );

  /// Per-prayer accent gradients.
  static LinearGradient prayerGradient(int index) => switch (index) {
        0 => const LinearGradient(colors: [Color(0xFF2B2A66), Color(0xFF8A5A9E)]), // fajr
        1 => const LinearGradient(colors: [Color(0xFFE9967A), Color(0xFFFFC27A)]), // sunrise
        2 => const LinearGradient(colors: [Color(0xFF3A86D4), Color(0xFF7CC4F2)]), // dhuhr
        3 => const LinearGradient(colors: [Color(0xFFE0A030), Color(0xFFF7D48D)]), // asr
        4 => const LinearGradient(colors: [Color(0xFFD8584A), Color(0xFFF2A05B)]), // maghrib
        _ => const LinearGradient(colors: [Color(0xFF1B2452), Color(0xFF4B3A86)]), // isha
      };
}

class TypeScale {
  TypeScale._();
  static const String ui = 'Cairo';
  static const String quran = 'AmiriQuran';

  static TextTheme textTheme(Color ink) => TextTheme(
        displayLarge: TextStyle(fontFamily: ui, fontSize: 52, fontWeight: FontWeight.w800, color: ink, height: 1.05),
        displayMedium: TextStyle(fontFamily: ui, fontSize: 40, fontWeight: FontWeight.w800, color: ink, height: 1.1),
        displaySmall: TextStyle(fontFamily: ui, fontSize: 32, fontWeight: FontWeight.w800, color: ink, height: 1.15),
        headlineMedium: TextStyle(fontFamily: ui, fontSize: 26, fontWeight: FontWeight.w800, color: ink, height: 1.25),
        headlineSmall: TextStyle(fontFamily: ui, fontSize: 22, fontWeight: FontWeight.w700, color: ink, height: 1.3),
        titleLarge: TextStyle(fontFamily: ui, fontSize: 19, fontWeight: FontWeight.w700, color: ink, height: 1.35),
        titleMedium: TextStyle(fontFamily: ui, fontSize: 16, fontWeight: FontWeight.w700, color: ink, height: 1.4),
        titleSmall: TextStyle(fontFamily: ui, fontSize: 14.5, fontWeight: FontWeight.w600, color: ink, height: 1.4),
        bodyLarge: TextStyle(fontFamily: ui, fontSize: 16, color: ink, height: 1.6),
        bodyMedium: TextStyle(fontFamily: ui, fontSize: 14.5, color: ink, height: 1.6),
        bodySmall: TextStyle(fontFamily: ui, fontSize: 12.5, color: ink.withValues(alpha: 0.72), height: 1.45),
        labelLarge: TextStyle(fontFamily: ui, fontSize: 15, fontWeight: FontWeight.w700, color: ink),
        labelMedium: TextStyle(fontFamily: ui, fontSize: 13, fontWeight: FontWeight.w700, color: ink),
        labelSmall: TextStyle(fontFamily: ui, fontSize: 11.5, fontWeight: FontWeight.w600, color: ink),
      );
}
