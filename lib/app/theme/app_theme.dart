import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_tokens.dart';

abstract final class AppTheme {
  static ThemeData light({bool useGoogleFonts = true}) =>
      _buildTheme(Brightness.light, useGoogleFonts: useGoogleFonts);

  static ThemeData dark({bool useGoogleFonts = true}) =>
      _buildTheme(Brightness.dark, useGoogleFonts: useGoogleFonts);

  static ThemeData _buildTheme(
    Brightness brightness, {
    required bool useGoogleFonts,
  }) {
    final isDark = brightness == Brightness.dark;
    final monoFamily = useGoogleFonts
        ? GoogleFonts.ibmPlexMono().fontFamily
        : 'monospace';
    final tokens = isDark
        ? VetoTokens.dark(monoFontFamily: monoFamily)
        : VetoTokens.light(monoFontFamily: monoFamily);

    final baseTextTheme = _buildTextTheme(
      tokens,
      useGoogleFonts: useGoogleFonts,
    );

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: tokens.coral,
      onPrimary: const Color(0xFFFFFDF8),
      secondary: tokens.winnerAccent,
      onSecondary: tokens.winnerOnAccent,
      error: tokens.error,
      onError: const Color(0xFFFFFDF8),
      surface: tokens.surface,
      onSurface: tokens.ink,
      surfaceContainerHighest: tokens.muted,
      outline: tokens.border,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: tokens.canvas,
      textTheme: baseTextTheme,
      extensions: [tokens],
      appBarTheme: AppBarTheme(
        backgroundColor: tokens.canvas,
        foregroundColor: tokens.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: baseTextTheme.titleLarge,
      ),
      dividerTheme: DividerThemeData(
        color: tokens.border.withValues(alpha: isDark ? 0.8 : 0.16),
        thickness: 1.5,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: tokens.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(VetoTokens.radiusMd),
          borderSide: BorderSide(color: tokens.border, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(VetoTokens.radiusMd),
          borderSide: BorderSide(color: tokens.border, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(VetoTokens.radiusMd),
          borderSide: BorderSide(color: tokens.coral, width: 2),
        ),
        hintStyle: baseTextTheme.bodyMedium?.copyWith(color: tokens.inkSecondary),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: tokens.ink,
        contentTextStyle: baseTextTheme.bodyMedium?.copyWith(
          color: tokens.canvas,
          fontWeight: FontWeight.w600,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(VetoTokens.radiusMd),
        ),
      ),
    );
  }

  static TextTheme _buildTextTheme(
    VetoTokens tokens, {
    required bool useGoogleFonts,
  }) {
    TextStyle displayStyle({
      required double size,
      required FontWeight weight,
      required double height,
      required double letterSpacing,
    }) {
      final base = TextStyle(
        fontSize: size,
        fontWeight: weight,
        height: height,
        letterSpacing: letterSpacing,
        color: tokens.ink,
      );
      return useGoogleFonts
          ? GoogleFonts.bricolageGrotesque(textStyle: base)
          : base;
    }

    TextStyle bodyStyle({
      required double size,
      required FontWeight weight,
      required double height,
      double letterSpacing = 0,
      Color? color,
    }) {
      final base = TextStyle(
        fontSize: size,
        fontWeight: weight,
        height: height,
        letterSpacing: letterSpacing,
        color: color ?? tokens.ink,
      );
      return useGoogleFonts
          ? GoogleFonts.plusJakartaSans(textStyle: base)
          : base;
    }

    return TextTheme(
      displaySmall: displayStyle(
        size: 36,
        weight: FontWeight.w800,
        height: 1.08,
        letterSpacing: -1.0,
      ),
      headlineLarge: displayStyle(
        size: 28,
        weight: FontWeight.w700,
        height: 1.15,
        letterSpacing: -0.6,
      ),
      headlineMedium: displayStyle(
        size: 22,
        weight: FontWeight.w700,
        height: 1.2,
        letterSpacing: -0.3,
      ),
      titleLarge: displayStyle(
        size: 20,
        weight: FontWeight.w700,
        height: 1.25,
        letterSpacing: -0.2,
      ),
      titleMedium: bodyStyle(
        size: 18,
        weight: FontWeight.w700,
        height: 1.3,
        letterSpacing: -0.1,
      ),
      titleSmall: bodyStyle(
        size: 15,
        weight: FontWeight.w700,
        height: 1.3,
      ),
      bodyLarge: bodyStyle(
        size: 16,
        weight: FontWeight.w500,
        height: 1.45,
      ),
      bodyMedium: bodyStyle(
        size: 14,
        weight: FontWeight.w500,
        height: 1.45,
      ),
      bodySmall: bodyStyle(
        size: 13,
        weight: FontWeight.w500,
        height: 1.4,
        color: tokens.inkSecondary,
      ),
      labelLarge: bodyStyle(
        size: 15,
        weight: FontWeight.w700,
        height: 1.2,
      ),
    );
  }
}
