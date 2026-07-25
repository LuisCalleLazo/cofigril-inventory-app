import 'package:flutter/material.dart';
import '../tokens/app_radius.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';

class AppButtonTheme {
  AppButtonTheme._();

  static ElevatedButtonThemeData elevated(ColorScheme colors) =>
      ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.primary,
          foregroundColor: colors.onPrimary,
          disabledBackgroundColor: colors.onSurface.withValues(alpha: 0.12),
          disabledForegroundColor: colors.onSurface.withValues(alpha: 0.38),
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.buttonRadius,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          textStyle: AppTypography.labelLarge,
          minimumSize: const Size(64, 44),
        ),
      );

  static OutlinedButtonThemeData outlined(ColorScheme colors) =>
      OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.primary,
          disabledForegroundColor: colors.onSurface.withValues(alpha: 0.38),
          side: BorderSide(color: colors.outline),
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.buttonRadius,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          textStyle: AppTypography.labelLarge,
          minimumSize: const Size(64, 44),
        ),
      );

  static TextButtonThemeData text(ColorScheme colors) => TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: colors.primary,
      disabledForegroundColor: colors.onSurface.withValues(alpha: 0.38),
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.base,
        vertical: AppSpacing.sm,
      ),
      textStyle: AppTypography.labelLarge,
      minimumSize: const Size(48, 40),
    ),
  );

  static FilledButtonThemeData filled(ColorScheme colors) =>
      FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colors.primaryContainer,
          foregroundColor: colors.onPrimaryContainer,
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.buttonRadius,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          textStyle: AppTypography.labelLarge,
          minimumSize: const Size(64, 44),
        ),
      );
}
