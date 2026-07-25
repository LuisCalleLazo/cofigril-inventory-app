import 'package:flutter/material.dart';

class AppRadius {
  AppRadius._();

  static const double sm = 4;
  static const double md = 8;
  static const double lg = 12;
  static const double xl = 16;
  static const double full = 999;

  static const BorderRadius cardRadius = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius buttonRadius = BorderRadius.all(
    Radius.circular(md),
  );
  static const BorderRadius inputRadius = BorderRadius.all(Radius.circular(md));
  static const BorderRadius badgeRadius = BorderRadius.all(
    Radius.circular(full),
  );
}
