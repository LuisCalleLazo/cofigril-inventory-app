import 'package:flutter/material.dart';
import '../tokens/app_typography.dart';
import '../tokens/app_spacing.dart';

class AppAppBarTheme {
  AppAppBarTheme._();

  static AppBarTheme build(ColorScheme colors) => AppBarTheme(
    backgroundColor: colors.surface,
    foregroundColor: colors.onSurface,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 1,
    shadowColor: colors.shadow.withValues(alpha: 0.08),
    titleTextStyle: AppTypography.titleLarge.copyWith(color: colors.onSurface),
    toolbarHeight: 64,
    titleSpacing: AppSpacing.base,
    centerTitle: false,
  );
}
