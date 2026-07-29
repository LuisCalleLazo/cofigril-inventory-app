import 'package:flutter/material.dart';

class CurrencyHelper {
  static const Map<String, String> _countryNames = {
    'BOL': 'Bolivia',
    'PEN': 'Perú',
    'CLP': 'Chile',
    'ARS': 'Argentina',
    'COP': 'Colombia',
    'USD': 'Estados Unidos',
  };

  static const Map<String, Color> _countryColors = {
    'BOL': Color(0xFF007A33), // Verde
    'PEN': Color(0xFFD91023), // Rojo
    'CLP': Color(0xFF0039A6), // Azul
    'ARS': Color(0xFF75AADB), // Celeste
    'COP': Color(0xFFFCD116), // Amarillo
    'USD': Color(0xFF3C3B6E), // Azul bandera EE.UU.
  };

  static String getCountryName(String currencyCode) {
    return _countryNames[currencyCode.toUpperCase()] ?? currencyCode;
  }

  static Color getCountryColor(String currencyCode) {
    return _countryColors[currencyCode.toUpperCase()] ?? Colors.grey;
  }
}
