import 'package:flutter/material.dart';
import '../tokens/app_radius.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';

class AppInputTheme {
  AppInputTheme._();

  static InputDecorationTheme build(ColorScheme colors) => InputDecorationTheme(
    filled: true,
    fillColor: colors.surfaceContainerLowest,

    contentPadding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.base,
      vertical: AppSpacing.md,
    ),

    // ── Bordes ────────────────────────────────────────────────────────────
    border: OutlineInputBorder(
      borderRadius: AppRadius.inputRadius,
      borderSide: BorderSide(color: colors.outline, width: 1),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: AppRadius.inputRadius,
      borderSide: BorderSide(color: colors.outline, width: 1),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: AppRadius.inputRadius,
      borderSide: BorderSide(color: colors.primary, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: AppRadius.inputRadius,
      borderSide: BorderSide(color: colors.error, width: 1),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: AppRadius.inputRadius,
      borderSide: BorderSide(color: colors.error, width: 1.5),
    ),
    disabledBorder: OutlineInputBorder(
      borderRadius: AppRadius.inputRadius,
      borderSide: BorderSide(color: colors.outlineVariant, width: 1),
    ),

    // ── Texto ─────────────────────────────────────────────────────────────
    labelStyle: AppTypography.bodyMedium.copyWith(
      color: colors.onSurfaceVariant,
    ),
    hintStyle: AppTypography.bodyMedium.copyWith(
      color: colors.onSurfaceVariant.withOpacity(0.6),
    ),
    errorStyle: AppTypography.labelSmall.copyWith(color: colors.error),
    floatingLabelStyle: WidgetStateTextStyle.resolveWith((states) {
      if (states.contains(WidgetState.focused)) {
        return AppTypography.labelMedium.copyWith(color: colors.primary);
      }
      if (states.contains(WidgetState.error)) {
        return AppTypography.labelMedium.copyWith(color: colors.error);
      }
      return AppTypography.labelMedium.copyWith(color: colors.onSurfaceVariant);
    }),

    // ── Iconos ────────────────────────────────────────────────────────────
    prefixIconColor: colors.onSurfaceVariant,
    suffixIconColor: colors.onSurfaceVariant,
  );
}
