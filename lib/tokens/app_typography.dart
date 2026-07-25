import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Escala tipográfica del sistema.
/// Usa Inter para UI y display. Cambiar la fuente aquí la cambia en toda la app.
class AppTypography {
  AppTypography._();

  // ── Familia base ──────────────────────────────────────────────────────────
  static TextStyle _inter(
    double size,
    FontWeight weight, {
    double? height,
    double? letterSpacing,
  }) => GoogleFonts.inter(
    fontSize: size,
    fontWeight: weight,
    height: height,
    letterSpacing: letterSpacing,
  );

  // ── Display ───────────────────────────────────────────────────────────────
  static TextStyle get displayLarge =>
      _inter(57, FontWeight.w700, height: 1.12, letterSpacing: -1.5);
  static TextStyle get displayMedium =>
      _inter(45, FontWeight.w700, height: 1.15, letterSpacing: -1.0);
  static TextStyle get displaySmall =>
      _inter(36, FontWeight.w600, height: 1.2, letterSpacing: -0.5);

  // ── Headline ──────────────────────────────────────────────────────────────
  static TextStyle get headlineLarge =>
      _inter(32, FontWeight.w600, height: 1.25);
  static TextStyle get headlineMedium =>
      _inter(28, FontWeight.w600, height: 1.28);
  static TextStyle get headlineSmall =>
      _inter(24, FontWeight.w600, height: 1.3);

  // ── Title ─────────────────────────────────────────────────────────────────
  static TextStyle get titleLarge => _inter(22, FontWeight.w600, height: 1.35);
  static TextStyle get titleMedium =>
      _inter(16, FontWeight.w500, height: 1.4, letterSpacing: 0.15);
  static TextStyle get titleSmall =>
      _inter(14, FontWeight.w500, height: 1.4, letterSpacing: 0.1);

  // ── Body ──────────────────────────────────────────────────────────────────
  static TextStyle get bodyLarge => _inter(16, FontWeight.w400, height: 1.6);
  static TextStyle get bodyMedium =>
      _inter(14, FontWeight.w400, height: 1.57, letterSpacing: 0.25);
  static TextStyle get bodySmall =>
      _inter(12, FontWeight.w400, height: 1.5, letterSpacing: 0.4);

  // ── Label ─────────────────────────────────────────────────────────────────
  static TextStyle get labelLarge =>
      _inter(14, FontWeight.w500, height: 1.4, letterSpacing: 0.1);
  static TextStyle get labelMedium =>
      _inter(12, FontWeight.w500, height: 1.33, letterSpacing: 0.5);
  static TextStyle get labelSmall =>
      _inter(11, FontWeight.w500, height: 1.45, letterSpacing: 0.5);

  // ── TextTheme para MaterialApp ────────────────────────────────────────────
  static TextTheme get textTheme => TextTheme(
    displayLarge: displayLarge,
    displayMedium: displayMedium,
    displaySmall: displaySmall,
    headlineLarge: headlineLarge,
    headlineMedium: headlineMedium,
    headlineSmall: headlineSmall,
    titleLarge: titleLarge,
    titleMedium: titleMedium,
    titleSmall: titleSmall,
    bodyLarge: bodyLarge,
    bodyMedium: bodyMedium,
    bodySmall: bodySmall,
    labelLarge: labelLarge,
    labelMedium: labelMedium,
    labelSmall: labelSmall,
  );
}
