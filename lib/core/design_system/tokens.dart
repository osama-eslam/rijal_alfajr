import 'package:material_ui/material_ui.dart';

/// Design tokens: spacing, radii, elevation, colors, typography scale.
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
  static const double lg = 26;
  static const double xl = 34;
  static BorderRadius get card => BorderRadius.circular(lg);
  static BorderRadius get chip => BorderRadius.circular(md);
}

class Elev {
  Elev._();
  static List<BoxShadow> soft(Color c) => [
        BoxShadow(color: c.withValues(alpha: 0.18), blurRadius: 24, offset: const Offset(0, 10)),
      ];
}

class Palette {
  Palette._();
  static const navy = Color(0xFF0B1E3F);
  static const navyDeep = Color(0xFF07142B);
  static const indigo = Color(0xFF2B2A66);
  static const gold = Color(0xFFF2B84B);
  static const goldSoft = Color(0xFFF7D48D);
  static const sunrise = Color(0xFFFF9A5A);
  static const rose = Color(0xFFE77B7B);
  static const sky = Color(0xFF6FA8DC);
  static const mint = Color(0xFF59C3A3);
  static const paper = Color(0xFFF6F4EF);
  static const sepiaBg = Color(0xFFF4ECD8);
  static const sepiaInk = Color(0xFF5B4636);
  static const ink = Color(0xFF15213A);
}

class TypeScale {
  TypeScale._();
  static const String ui = 'Cairo';
  static const String quran = 'AmiriQuran';

  static TextTheme textTheme(Color ink) => TextTheme(
        displayLarge: TextStyle(fontFamily: ui, fontSize: 48, fontWeight: FontWeight.w800, color: ink, height: 1.1),
        displayMedium: TextStyle(fontFamily: ui, fontSize: 36, fontWeight: FontWeight.w800, color: ink, height: 1.15),
        headlineMedium: TextStyle(fontFamily: ui, fontSize: 26, fontWeight: FontWeight.w700, color: ink),
        headlineSmall: TextStyle(fontFamily: ui, fontSize: 22, fontWeight: FontWeight.w700, color: ink),
        titleLarge: TextStyle(fontFamily: ui, fontSize: 19, fontWeight: FontWeight.w700, color: ink),
        titleMedium: TextStyle(fontFamily: ui, fontSize: 16, fontWeight: FontWeight.w600, color: ink),
        titleSmall: TextStyle(fontFamily: ui, fontSize: 14, fontWeight: FontWeight.w600, color: ink),
        bodyLarge: TextStyle(fontFamily: ui, fontSize: 16, color: ink, height: 1.5),
        bodyMedium: TextStyle(fontFamily: ui, fontSize: 14, color: ink, height: 1.5),
        bodySmall: TextStyle(fontFamily: ui, fontSize: 12, color: ink.withValues(alpha: 0.75), height: 1.4),
        labelLarge: TextStyle(fontFamily: ui, fontSize: 15, fontWeight: FontWeight.w700, color: ink),
        labelMedium: TextStyle(fontFamily: ui, fontSize: 13, fontWeight: FontWeight.w600, color: ink),
        labelSmall: TextStyle(fontFamily: ui, fontSize: 11, fontWeight: FontWeight.w600, color: ink),
      );
}
