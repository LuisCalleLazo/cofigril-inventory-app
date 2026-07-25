import 'package:flutter/material.dart';
import '../tokens/app_radius.dart';

class AppCardTheme {
  AppCardTheme._();

  static CardThemeData build(ColorScheme colors) => CardThemeData(
    elevation: 0,
    color: colors.surfaceContainerLow,
    surfaceTintColor: Colors.transparent,
    shape: RoundedRectangleBorder(
      borderRadius: AppRadius.cardRadius,
      side: BorderSide(color: colors.outlineVariant, width: 1),
    ),
    margin: EdgeInsets.zero,
    clipBehavior: Clip.antiAlias,
  );
}
