import 'package:cofigril_app/utils/constants.dart';
import 'package:cofigril_app/utils/location_helper.dart';

class SubsidiaryModel {
  final int id;
  final double? latitude;
  final double? longitude;
  final String country;
  final String city;
  final String? address;

  SubsidiaryModel({
    required this.id,
    this.latitude,
    this.longitude,
    required this.country,
    required this.city,
    this.address,
  });

  factory SubsidiaryModel.fromJson(Map<String, dynamic> json) {
    // La API devuelve latitude / longitude directamente
    double? lat = (json['latitude'] as num?)?.toDouble();
    double? lng = (json['longitude'] as num?)?.toDouble();

    // Compatibilidad: Point de NetTopologySuite en "location"
    final location = json['location'];
    if ((lat == null || lng == null) && location is Map<String, dynamic>) {
      final coords = location['coordinates'];
      if (coords is List && coords.length == 2) {
        lng = (coords[0] as num).toDouble();
        lat = (coords[1] as num).toDouble();
      }
    }

    return SubsidiaryModel(
      id: json['id'] as int,
      latitude: lat,
      longitude: lng,
      country: json['country'] as String,
      city: json['city'] as String,
      address: json['address'] as String?,
    );
  }

  /// Nombre de la ciudad a partir del código (LPZ -> La Paz).
  String get cityName {
    final id = LocationHelper.getDepartmentId(city);
    return cities.where((c) => c.id == id).firstOrNull?.label ?? city;
  }

  /// Texto para mostrar la sucursal (dropdowns, tarjetas).
  String get displayName =>
      (address == null || address!.trim().isEmpty)
          ? cityName
          : '${address!.trim()} - $cityName';

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'location': latitude != null && longitude != null
          ? {
              'type': 'Point',
              'coordinates': [longitude, latitude]
            }
          : null,
      'country': country,
      'city': city,
      'address': address,
    };
  }
}