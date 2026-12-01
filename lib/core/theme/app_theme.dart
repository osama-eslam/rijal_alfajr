import 'package:material_ui/material_ui.dart';

import '../design_system/tokens.dart';

enum AppThemeChoice { system, light, dark, sepia }

/// Extra colors not covered by ColorScheme.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.card,
    required this.cardBorder,
    required this.muted,
    required this.accent,
    required this.success,
    required this.quranInk,
    required this.quranPaper,
    required this.isDarkSurface,
  });

  final Color card;
  final Color cardBorder;
  final Color muted;
  final Color accent;
  final Color success;
  final Color quranInk;
  final Color quranPaper;
  final bool isDarkSurface;

  static AppColors of(BuildContext context) => Theme.of(context).extension<AppColors>()!;

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) => t < 0.5 ? this : (other as AppColors? ?? this);
}

class AppTheme {
  AppTheme._();

  static ThemeData build(AppThemeChoice choice, Brightness platform) {
    final effective = choice == AppThemeChoice.system
        ? (platform == Brightness.dark ? AppThemeChoice.dark : AppThemeChoice.light)
        : choice;
    switch (effective) {
      case AppThemeChoice.dark:
        return _theme(
          brightness: Brightness.dark,
          bg: Palette.navyDeep,
          surface: Palette.navy,
          ink: const Color(0xFFF3F1EA),
          colors: AppColors(
            card: Colors.white.withValues(alpha: 0.07),
            cardBorder: Colors.white.withValues(alpha: 0.12),
            muted: const Color(0xFFAAB4CC),
            accent: Palette.gold,
            success: Palette.mint,
            quranInk: const Color(0xFFF1EBDD),
            quranPaper: const Color(0xFF0E1A33),
            isDarkSurface: true,
          ),
        );
      case AppThemeChoice.sepia:
        return _theme(
          brightness: Brightness.light,
          bg: Palette.sepiaBg,
          surface: const Color(0xFFFBF5E6),
          ink: Palette.sepiaInk,
          colors: AppColors(
            card: const Color(0xFFFFFAEE).withValues(alpha: 0.92),
            cardBorder: const Color(0xFFE4D3AE),
            muted: const Color(0xFF8C7660),
            accent: const Color(0xFFB7791F),
            success: const Color(0xFF3F8F6B),
            quranInk: const Color(0xFF3E2C1C),
            quranPaper: const Color(0xFFF7EDD5),
            isDarkSurface: false,
          ),
        );
      case AppThemeChoice.light:
      case AppThemeChoice.system:
        return _theme(
          brightness: Brightness.light,
          bg: Palette.paper,
          surface: Colors.white,
          ink: Palette.ink,
          colors: AppColors(
            card: Colors.white.withValues(alpha: 0.9),
            cardBorder: const Color(0xFFE6E2D8),
            muted: const Color(0xFF6B7590),
            accent: const Color(0xFFD99A1E),
            success: const Color(0xFF2E9E78),
            quranInk: const Color(0xFF1B1B1B),
            quranPaper: const Color(0xFFFFFDF7),
            isDarkSurface: false,
          ),
        );
    }
  }

  static ThemeData _theme({
    required Brightness brightness,
    required Color bg,
    required Color surface,
    required Color ink,
    required AppColors colors,
  }) {
    final scheme = ColorScheme.fromSeed(
      seedColor: Palette.indigo,
      brightness: brightness,
      primary: brightness == Brightness.dark ? Palette.gold : Palette.indigo,
      secondary: Palette.gold,
      surface: surface,
    );
    final text = TypeScale.textTheme(ink);
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      fontFamily: TypeScale.ui,
      textTheme: text,
      extensions: [colors],
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: ink,
        titleTextStyle: text.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: colors.card,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: Radii.card),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.xl))),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        shape: RoundedRectangleBorder(borderRadius: Radii.card),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52),
          shape: RoundedRectangleBorder(borderRadius: Radii.chip),
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: RoundedRectangleBorder(borderRadius: Radii.chip),
          textStyle: text.labelLarge,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Colors.white : null),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? colors.accent : null),
      ),
      sliderTheme: SliderThemeData(activeTrackColor: colors.accent, thumbColor: colors.accent),
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(borderRadius: Radii.chip),
        titleTextStyle: text.titleSmall,
        subtitleTextStyle: text.bodySmall,
      ),
      dividerTheme: DividerThemeData(color: colors.cardBorder, thickness: 1),
    );
  }
}
