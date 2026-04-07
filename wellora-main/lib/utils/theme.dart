import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ── Colors (extracted from Figma) ──────────────────────────────────────────
class WColors {
  static const primary     = Color(0xFF217F1D);
  static const primaryLight= Color(0xFFF1FFF1);
  static const primaryMuted= Color(0x63217F1D);

  static const n100 = Color(0xFFFFFFFF); // white
  static const n200 = Color(0xFFF6F8FC);
  static const n300 = Color(0xFFEBEFF6);
  static const n400 = Color(0xFFB7C0D2);
  static const n500 = Color(0xFF868DA6);

  static const heading   = Color(0xFF000000);
  static const paragraph = Color(0xFF5D5D5D);
  static const error     = Color(0xFFD32F2F);
  static const cardBg    = Color(0xFFF4F4F4);
  static const cardBg2   = Color(0xFFF8F8F8);
  static const bgGrey    = Color(0xFFF2F2F7);
}

// ── Text Styles (Inter font, Figma spec) ─────────────────────────────────────
class WText {
  static TextStyle h1({Color? color}) => GoogleFonts.inter(
      fontSize: 32, fontWeight: FontWeight.w500,
      color: color ?? WColors.heading, height: 1.2, letterSpacing: -0.5);

  static TextStyle h2({Color? color}) => GoogleFonts.inter(
      fontSize: 28, fontWeight: FontWeight.w500,
      color: color ?? WColors.heading, height: 1.25);

  static TextStyle h3({Color? color}) => GoogleFonts.inter(
      fontSize: 22, fontWeight: FontWeight.w600,
      color: color ?? WColors.heading, height: 1.3);

  static TextStyle h4({Color? color}) => GoogleFonts.inter(
      fontSize: 20, fontWeight: FontWeight.w500,
      color: color ?? WColors.heading, height: 1.4);

  static TextStyle bodyM({Color? color}) => GoogleFonts.inter(
      fontSize: 16, fontWeight: FontWeight.w500,
      color: color ?? WColors.heading, height: 1.5);

  static TextStyle bodyR({Color? color}) => GoogleFonts.inter(
      fontSize: 16, fontWeight: FontWeight.w400,
      color: color ?? WColors.paragraph, height: 1.5);

  static TextStyle small({Color? color}) => GoogleFonts.inter(
      fontSize: 14, fontWeight: FontWeight.w400,
      color: color ?? WColors.paragraph, height: 1.4);

  static TextStyle label({Color? color, FontWeight? weight}) => GoogleFonts.inter(
      fontSize: 12, fontWeight: weight ?? FontWeight.w500,
      color: color ?? WColors.n500, letterSpacing: 0.5, height: 1.4);

  static TextStyle btn({Color? color}) => GoogleFonts.inter(
      fontSize: 16, fontWeight: FontWeight.w500,
      color: color ?? Colors.white, height: 1.5);
}

// ── Theme ────────────────────────────────────────────────────────────────────
class AppTheme {
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: WColors.primary,
      primary: WColors.primary,
      error: WColors.error,
    ),
    scaffoldBackgroundColor: WColors.n100,
    textTheme: GoogleFonts.interTextTheme(),
    appBarTheme: AppBarTheme(
      backgroundColor: WColors.n100,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: WText.h4(),
      iconTheme: const IconThemeData(color: WColors.heading),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: WColors.primary,
        foregroundColor: Colors.white,
        disabledBackgroundColor: WColors.n400,
        minimumSize: const Size(double.infinity, 56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(80)),
        elevation: 0,
        textStyle: WText.btn(),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: WColors.heading,
        side: const BorderSide(color: WColors.n300),
        minimumSize: const Size(double.infinity, 56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(80)),
        textStyle: WText.bodyM(),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: WColors.n100,
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(80),
        borderSide: const BorderSide(color: WColors.n300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(80),
        borderSide: const BorderSide(color: WColors.n300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(80),
        borderSide: const BorderSide(color: WColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(80),
        borderSide: const BorderSide(color: WColors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(80),
        borderSide: const BorderSide(color: WColors.error, width: 1.5),
      ),
      hintStyle: WText.bodyR(color: WColors.n400),
      errorStyle: WText.small(color: WColors.error),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: MaterialStateProperty.resolveWith(
          (s) => s.contains(MaterialState.selected) ? WColors.primary : WColors.n400),
      trackColor: MaterialStateProperty.resolveWith(
          (s) => s.contains(MaterialState.selected)
              ? WColors.primary.withOpacity(0.3)
              : WColors.n300),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: WColors.primary,
      thumbColor: WColors.primary,
      overlayColor: WColors.primary.withOpacity(0.12),
      inactiveTrackColor: WColors.n300,
      trackHeight: 4,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: WColors.primary,
      linearTrackColor: WColors.n300,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}
