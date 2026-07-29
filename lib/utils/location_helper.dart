class LocationHelper {
  static const Map<int, String> departmentCodes = {
    1: 'LPZ', // La Paz
    2: 'CBB', // Cochabamba
    3: 'SCZ', // Santa Cruz
    4: 'ORU', // Oruro
    5: 'PTS', // Potosí
    6: 'CHQ', // Chuquisaca
    7: 'TJA', // Tarija
    8: 'BEN', // Beni
    9: 'PND', // Pando
  };

  static const Map<int, String> countryCodes = {
    1: 'BOL', // Bolivia
    2: 'PER', // Perú
    3: 'USA', // Estados Unidos
    4: 'ARG', // Argentina
    5: 'CHL', // Chile
    6: 'COL', // Colombia
  };

  static const Map<String, int> departmentIds = {
    'LPZ': 1,
    'CBB': 2,
    'SCZ': 3,
    'ORU': 4,
    'PTS': 5,
    'CHQ': 6,
    'TJA': 7,
    'BEN': 8,
    'PND': 9,
  };

  static const Map<String, int> countryIds = {
    'BOL': 1,
    'PER': 2,
    'USA': 3,
    'ARG': 4,
    'CHL': 5,
    'COL': 6,
  };

  static String getDepartmentCode(int? id) {
    return departmentCodes[id] ?? '';
  }

  static String getCountryCode(int? id) {
    return countryCodes[id] ?? '';
  }

  static int? getDepartmentId(String? code) {
    if (code == null) return null;
    return departmentIds[code.toUpperCase()];
  }

  static int? getCountryId(String? code) {
    if (code == null) return null;
    return countryIds[code.toUpperCase()];
  }
}
