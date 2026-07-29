// lib/models/SubsidiaryModel.dart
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
    // Manejar el Point de NetTopologySuite
    dynamic location = json['location'];
    double? lat;
    double? lng;

    if (location != null && location is Map<String, dynamic>) {
      // Dependiendo de cómo venga el Point en el JSON
      if (location['coordinates'] != null) {
        final coords = location['coordinates'] as List;
        if (coords.length == 2) {
          lng = (coords[0] as num).toDouble();
          lat = (coords[1] as num).toDouble();
        }
      } else if (location['latitude'] != null && location['longitude'] != null) {
        lat = (location['latitude'] as num).toDouble();
        lng = (location['longitude'] as num).toDouble();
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