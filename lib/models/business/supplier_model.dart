import 'package:cofigril_app/models/user/person_model.dart';

class SupplierModel {
  final int id;
  final String supplierCode;
  final String name;
  final String abbreviation;
  final String? observation;
  final double rating;
  final PersonModel person;

  SupplierModel({
    required this.id,
    required this.supplierCode,
    required this.name,
    required this.abbreviation,
    this.observation,
    required this.rating,
    required this.person,
  });

  factory SupplierModel.fromJson(Map<String, dynamic> json) {
    return SupplierModel(
      id: json['id'] as int,
      supplierCode: json['supplierCode'] ?? '',
      name: json['name'] ?? '',
      abbreviation: json['abbreviation'] ?? '',
      observation: json['observation'] as String?,
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      person: PersonModel.fromJson(json['person'] as Map<String, dynamic>),
    );
  }

  /// Nombre completo derivado de la persona
  String get fullName => '${person.firstNameDad} ${person.lastNameDad}'.trim();
}
