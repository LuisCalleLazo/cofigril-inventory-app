import 'package:cofigril_app/tokens/app_typography.dart';
import 'package:flutter/material.dart';
import 'app_input_theme.dart';
import 'app_card_theme.dart';
import 'app_button_theme.dart';
import 'app_appbar_theme.dart';

/// Punto de entrada central del sistema de diseño.
///
/// Cada shell app llama a [AppTheme.light] y [AppTheme.dark]
/// pasando su propio [seedColor]. El resto de tokens (tipografía,
/// bordes, inputs, cards) son compartidos y no cambian por app.
///
/// Uso en una shell app:
/// ```dart
/// MaterialApp.router(
///   theme:     AppTheme.light(seedColor: Color(0xFF4F46E5)),
///   darkTheme: AppTheme.dark(seedColor: Color(0xFF4F46E5)),
/// )
/// ```
class AppTheme {
  AppTheme._();

  // ── Constructores públicos ─────────────────────────────────────────────────

  static ThemeData light({required Color seedColor}) {
    final colors = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: Brightness.light,
    );
    return _build(colors);
  }

  static ThemeData dark({required Color seedColor}) {
    final colors = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: Brightness.dark,
    );
    return _build(colors);
  }

  // ── Builder interno ────────────────────────────────────────────────────────

  static ThemeData _build(ColorScheme colors) => ThemeData(
    useMaterial3: true,
    colorScheme: colors,

    // ── Tipografía ───────────────────────────────────────────────────────
    textTheme: AppTypography.textTheme.apply(
      bodyColor: colors.onSurface,
      displayColor: colors.onSurface,
    ),

    // ── Superficie y fondo ───────────────────────────────────────────────
    scaffoldBackgroundColor: colors.surface,
    canvasColor: colors.surface,
    dividerColor: colors.outlineVariant,
    dividerTheme: DividerThemeData(
      color: colors.outlineVariant,
      thickness: 1,
      space: 1,
    ),

    // ── Componentes ──────────────────────────────────────────────────────
    appBarTheme: AppAppBarTheme.build(colors),
    cardTheme: AppCardTheme.build(colors),
    inputDecorationTheme: AppInputTheme.build(colors),
    elevatedButtonTheme: AppButtonTheme.elevated(colors),
    outlinedButtonTheme: AppButtonTheme.outlined(colors),
    textButtonTheme: AppButtonTheme.text(colors),
    filledButtonTheme: AppButtonTheme.filled(colors),

    // ── Otros ────────────────────────────────────────────────────────────
    chipTheme: ChipThemeData(
      backgroundColor: colors.surfaceContainerLow,
      selectedColor: colors.primaryContainer,
      labelStyle: AppTypography.labelMedium.copyWith(color: colors.onSurface),
      side: BorderSide(color: colors.outlineVariant),
      shape: const StadiumBorder(),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: colors.inverseSurface,
      contentTextStyle: AppTypography.bodyMedium.copyWith(
        color: colors.onInverseSurface,
      ),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: colors.surfaceContainerHigh,
      surfaceTintColor: Colors.transparent,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      titleTextStyle: AppTypography.titleLarge.copyWith(
        color: colors.onSurface,
      ),
      contentTextStyle: AppTypography.bodyMedium.copyWith(
        color: colors.onSurfaceVariant,
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colors.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      elevation: 2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    ),
    listTileTheme: ListTileThemeData(
      tileColor: Colors.transparent,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      titleTextStyle: AppTypography.bodyLarge.copyWith(color: colors.onSurface),
      subtitleTextStyle: AppTypography.bodyMedium.copyWith(
        color: colors.onSurfaceVariant,
      ),
      leadingAndTrailingTextStyle: AppTypography.labelSmall,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? colors.onPrimary
            : colors.outline,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? colors.primary
            : colors.surfaceContainerHighest,
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? colors.primary
            : Colors.transparent,
      ),
      checkColor: WidgetStateProperty.all(colors.onPrimary),
      side: BorderSide(color: colors.outline, width: 1.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
    ),
  );
}
