import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Material 3 theme tuned to the precision-instrument palette.
abstract final class AppTheme {
  static ThemeData dark() => _build(
        brightness: Brightness.dark,
        canvas: AppColors.canvas,
        surface: AppColors.surface,
        elevated: AppColors.surfaceElevated,
        ink: AppColors.ink,
        muted: AppColors.inkMuted,
        accent: AppColors.brass,
        hairline: AppColors.hairline,
        error: AppColors.terracotta,
      );

  static ThemeData light() => _build(
        brightness: Brightness.light,
        canvas: AppColors.lightCanvas,
        surface: AppColors.lightSurface,
        elevated: AppColors.lightSurfaceElevated,
        ink: AppColors.lightInk,
        muted: AppColors.lightInkMuted,
        accent: AppColors.lightBrass,
        hairline: AppColors.lightHairline,
        error: AppColors.terracotta,
      );

  static ThemeData _build({
    required Brightness brightness,
    required Color canvas,
    required Color surface,
    required Color elevated,
    required Color ink,
    required Color muted,
    required Color accent,
    required Color hairline,
    required Color error,
  }) {
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: accent,
      onPrimary: brightness == Brightness.dark ? AppColors.canvas : AppColors.ink,
      secondary: accent,
      onSecondary: brightness == Brightness.dark ? AppColors.canvas : AppColors.ink,
      error: error,
      onError: AppColors.ink,
      surface: surface,
      onSurface: ink,
      surfaceContainerHighest: elevated,
      onSurfaceVariant: muted,
      outline: hairline,
      outlineVariant: hairline,
      inverseSurface: ink,
      inversePrimary: accent,
      scrim: AppColors.scrim,
    );

    final textTheme = TextTheme(
      displayLarge: TextStyle(
        fontFamily: 'SpaceGrotesk',
        fontSize: 44,
        height: 1.08,
        fontWeight: FontWeight.w500,
        letterSpacing: -1.4,
        color: ink,
      ),
      headlineMedium: TextStyle(
        fontFamily: 'SpaceGrotesk',
        fontSize: 27,
        height: 1.16,
        fontWeight: FontWeight.w500,
        letterSpacing: -0.6,
        color: ink,
      ),
      titleLarge: TextStyle(
        fontFamily: 'SpaceGrotesk',
        fontSize: 20,
        height: 1.25,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
        color: ink,
      ),
      titleMedium: TextStyle(
        fontFamily: 'SpaceGrotesk',
        fontSize: 16,
        height: 1.35,
        fontWeight: FontWeight.w500,
        color: ink,
      ),
      bodyLarge: TextStyle(fontSize: 16, height: 1.45, color: ink),
      bodyMedium: TextStyle(fontSize: 14, height: 1.45, color: ink),
      bodySmall: TextStyle(fontSize: 12, height: 1.4, color: muted),
      labelLarge: TextStyle(
        fontFamily: 'SpaceGrotesk',
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        color: ink,
      ),
      labelSmall: TextStyle(
        fontFamily: 'IBMPlexMono',
        fontSize: 11,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.6,
        color: muted,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: canvas,
      textTheme: textTheme,
      dividerTheme: DividerThemeData(color: hairline, thickness: 1, space: 0),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: elevated,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: TextStyle(color: muted.withValues(alpha: 0.75), fontSize: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: hairline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: hairline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: accent, width: 1.4),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: error, width: 1.4),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: brightness == Brightness.dark ? AppColors.canvas : AppColors.ink,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(
            fontFamily: 'SpaceGrotesk',
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          side: BorderSide(color: hairline),
          minimumSize: const Size.fromHeight(50),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(
            fontFamily: 'SpaceGrotesk',
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: ink),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return accent;
          return muted;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return accent.withValues(alpha: 0.35);
          }
          return hairline;
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: elevated,
        contentTextStyle: TextStyle(fontSize: 13, color: ink),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        behavior: SnackBarBehavior.floating,
      ),
      splashFactory: InkSparkle.splashFactory,
    );
  }
}
