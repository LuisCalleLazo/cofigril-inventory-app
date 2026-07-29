import 'package:flutter/material.dart';

/// Convierte un color hexadecimal ("#RRGGBB", "RRGGBB", "#AARRGGBB")
/// a un [Color]. Si el string no es válido, retorna null en vez de
/// lanzar excepción (útil para no romper el build con datos sucios).
Color? colorFromHex(String? hexColor) {
  if (hexColor == null || hexColor.trim().isEmpty) return null;
  var hex = hexColor.replaceAll('#', '').trim();
  if (hex.length == 6) hex = 'FF$hex'; // sin alpha -> opaco
  if (hex.length != 8) return null;
  final value = int.tryParse(hex, radix: 16);
  if (value == null) return null;
  return Color(value);
}

String colorToHex(Color color, {bool includeAlpha = false}) {
  final argb = color.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase();
  return includeAlpha ? '#$argb' : '#${argb.substring(2)}';
}