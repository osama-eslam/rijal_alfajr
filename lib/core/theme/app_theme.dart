import 'package:material_ui/material_ui.dart';

import '../design_system/components.dart';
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
    required this.bgTop,
    required this.bgBottom,
    required this.pattern,
    required this.ink,
  });

  final Color card;
  final Color cardBorder;
  final Color muted;
  final Color accent;
  final Color success;
  final Color quranInk;
  final Color quranPaper;
  final bool isDarkSurface;
  final Color bgTop;
  final Color bgBottom;
  final Color pattern;
  final Color ink;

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
          surface: const Color(0xFF0E1B3D),
          colors: AppColors(
            card: Colors.white.withValues(alpha: 0.065),
            cardBorder: Colors.white.withValues(alpha: 0.11),
            muted: const Color(0xFF9AA6C4),
            accent: Palette.gold,
            success: Palette.mint,
            quranInk: const Color(0xFFF3ECDC),
            quranPaper: const Color(0xFF0A1530),
            isDarkSurface: true,
            bgTop: const Color(0xFF0D1C42),
            bgBottom: Palette.navyDeep,
            pattern: Palette.gold.withValues(alpha: 0.05),
            ink: const Color(0xFFF5F1E6),
          ),
        );
      case AppThemeChoice.sepia:
        return _theme(
          brightness: Brightness.light,
          surface: const Color(0xFFFBF5E6),
          colors: AppColors(
            card: const Color(0xFFFFFAEE),
            cardBorder: const Color(0xFFE4D3AE),
            muted: const Color(0xFF8C7660),
            accent: const Color(0xFFB0701A),
            success: const Color(0xFF3F8F6B),
            quranInk: const Color(0xFF3E2C1C),
            quranPaper: const Color(0xFFF7EDD5),
            isDarkSurface: false,
            bgTop: const Color(0xFFF8F0DC),
            bgBottom: Palette.sepiaBg,
            pattern: const Color(0xFFB0701A).withValues(alpha: 0.06),
            ink: Palette.sepiaInk,
          ),
        );
      case AppThemeChoice.light:
      case AppThemeChoice.system:
        return _theme(
          brightness: Brightness.light,
          surface: Colors.white,
          colors: AppColors(
            card: Colors.white,
            cardBorder: const Color(0xFFEADFC8),
            muted: const Color(0xFF66718C),
            accent: Palette.goldDeep,
            success: const Color(0xFF248F6B),
            quranInk: const Color(0xFF1B1B1B),
            quranPaper: const Color(0xFFFFFCF4),
            isDarkSurface: false,
            bgTop: const Color(0xFFFDFBF6),
            bgBottom: const Color(0xFFF3ECDD),
            pattern: Palette.goldDeep.withValues(alpha: 0.06),
            ink: Palette.ink,
          ),
        );
    }
  }

  static ThemeData _theme({required Brightness brightness, required Color surface, required AppColors colors}) {
    final ink = colors.ink;
    final scheme = ColorScheme.fromSeed(
      seedColor: Palette.indigo,
      brightness: brightness,
      primary: colors.accent,
      onPrimary: brightness == Brightness.dark ? Palette.navy : Colors.white,
      secondary: Palette.gold,
      surface: surface,
      onSurface: ink,
    );
    final text = TypeScale.textTheme(ink);
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      // Pages are transparent: every route paints AppBackground behind itself.
      scaffoldBackgroundColor: Colors.transparent,
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: BackdropPageTransitionsBuilder(),
        TargetPlatform.iOS: BackdropPageTransitionsBuilder(),
      }),
      fontFamily: TypeScale.ui,
      textTheme: text,
      extensions: [colors],
      iconTheme: IconThemeData(color: ink),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        foregroundColor: ink,
        titleTextStyle: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
      ),
      cardTheme: CardThemeData(color: colors.card, elevation: 0, shape: RoundedRectangleBorder(borderRadius: Radii.card)),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        showDragHandle: true,
        dragHandleColor: colors.accent.withValues(alpha: 0.6),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.xl))),
      ),
      dialogTheme: DialogThemeData(backgroundColor: surface, shape: RoundedRectangleBorder(borderRadius: Radii.card)),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: colors.isDarkSurface ? Palette.navy : Palette.indigo,
        headerForegroundColor: Colors.white,
        dividerColor: colors.cardBorder,
        shape: RoundedRectangleBorder(borderRadius: Radii.card),
        todayBorder: BorderSide(color: colors.accent),
        todayForegroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Palette.navy : colors.accent),
        dayBackgroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? colors.accent : null),
        dayForegroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Palette.navy : ink),
        yearBackgroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? colors.accent : null),
        cancelButtonStyle: TextButton.styleFrom(foregroundColor: colors.muted),
        confirmButtonStyle: TextButton.styleFrom(foregroundColor: colors.accent),
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: surface,
        shape: RoundedRectangleBorder(borderRadius: Radii.card),
        dialHandColor: colors.accent,
        dialBackgroundColor: colors.card,
        hourMinuteColor: colors.card,
        dayPeriodColor: colors.accent.withValues(alpha: 0.25),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: brightness == Brightness.dark ? const Color(0xFF1C2B55) : Palette.navy,
        contentTextStyle: text.bodyMedium?.copyWith(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: Radii.chip),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52),
          backgroundColor: colors.accent,
          foregroundColor: brightness == Brightness.dark ? Palette.navy : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: Radii.chip),
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 50),
          foregroundColor: ink,
          side: BorderSide(color: colors.accent.withValues(alpha: 0.6)),
          shape: RoundedRectangleBorder(borderRadius: Radii.chip),
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: colors.accent, textStyle: text.labelLarge)),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.card,
        border: OutlineInputBorder(borderRadius: Radii.chip, borderSide: BorderSide(color: colors.cardBorder)),
        enabledBorder: OutlineInputBorder(borderRadius: Radii.chip, borderSide: BorderSide(color: colors.cardBorder)),
        focusedBorder: OutlineInputBorder(borderRadius: Radii.chip, borderSide: BorderSide(color: colors.accent, width: 1.6)),
        hintStyle: text.bodyMedium?.copyWith(color: colors.muted),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? Colors.white : (colors.isDarkSurface ? Colors.white.withValues(alpha: 0.75) : colors.muted)),
        trackColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? colors.accent : colors.cardBorder.withValues(alpha: 0.6)),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? colors.accent : null),
        checkColor: WidgetStateProperty.all(brightness == Brightness.dark ? Palette.navy : Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: colors.accent,
        inactiveTrackColor: colors.cardBorder,
        thumbColor: colors.accent,
        overlayColor: colors.accent.withValues(alpha: 0.15),
        trackHeight: 6,
        valueIndicatorColor: colors.accent,
        valueIndicatorTextStyle: text.labelMedium?.copyWith(color: Palette.navy),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: colors.accent, linearTrackColor: colors.cardBorder),
      tabBarTheme: TabBarThemeData(
        labelColor: colors.accent,
        unselectedLabelColor: colors.muted,
        indicatorColor: colors.accent,
        dividerColor: Colors.transparent,
        labelStyle: text.titleSmall?.copyWith(fontWeight: FontWeight.w800),
        unselectedLabelStyle: text.titleSmall,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith(
              (s) => s.contains(WidgetState.selected) ? colors.accent.withValues(alpha: 0.2) : Colors.transparent),
          foregroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? colors.accent : ink),
          side: WidgetStateProperty.all(BorderSide(color: colors.cardBorder)),
        ),
      ),
      chipTheme: ChipThemeData(
        selectedColor: colors.accent.withValues(alpha: 0.22),
        backgroundColor: colors.card,
        side: BorderSide(color: colors.cardBorder),
        labelStyle: text.labelMedium,
        shape: RoundedRectangleBorder(borderRadius: Radii.chip),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: colors.accent,
        shape: RoundedRectangleBorder(borderRadius: Radii.chip),
        titleTextStyle: text.titleSmall,
        subtitleTextStyle: text.bodySmall,
      ),
      dividerTheme: DividerThemeData(color: colors.cardBorder, thickness: 1),
    );
  }
}
