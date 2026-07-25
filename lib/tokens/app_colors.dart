import 'package:flutter/material.dart';

/// Paleta de colores base del sistema.
/// Cada app puede pasar su propio [seedColor] a [AppTheme.of].
/// Estos son los colores fijos que no varían por app (neutros, estados).
class AppColors {
  AppColors._();

  // ── Neutros ──────────────────────────────────────────────────────────────
  static const white = Color(0xFFFFFFFF);
  static const black = Color(0xFF0D0D0D);

  static const neutral50 = Color(0xFFF9F9F8);
  static const neutral100 = Color(0xFFF1F0EE);
  static const neutral200 = Color(0xFFE2E1DE);
  static const neutral300 = Color(0xFFC8C7C3);
  static const neutral400 = Color(0xFF9E9D99);
  static const neutral500 = Color(0xFF75746F);
  static const neutral600 = Color(0xFF55544F);
  static const neutral700 = Color(0xFF3A3935);
  static const neutral800 = Color(0xFF232320);
  static const neutral900 = Color(0xFF141412);

  // ── Estados semánticos ────────────────────────────────────────────────────
  static const success = Color(0xFF22C55E);
  static const successBg = Color(0xFFF0FDF4);
  static const warning = Color(0xFFF59E0B);
  static const warningBg = Color(0xFFFFFBEB);
  static const error = Color(0xFFEF4444);
  static const errorBg = Color(0xFFFEF2F2);
  static const info = Color(0xFF3B82F6);
  static const infoBg = Color(0xFFEFF6FF);
}
