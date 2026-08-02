import 'package:cofigril_app/models/user/person_model.dart';
import 'package:cofigril_app/models/business/employee_model.dart';

class CustomerModel {
  final int id;
  final String customerCode;
  final String name;
  final String taxNumber;
  final String? description;
  final String? observation;
  final PersonModel person;
  final EmployeeSingleModel? salesPerson;

  CustomerModel({
    required this.id,
    required this.customerCode,
    required this.name,
    required this.taxNumber,
    this.description,
    this.observation,
    required this.person,
    this.salesPerson,
  });

  factory CustomerModel.fromJson(Map<String, dynamic> json) {
    return CustomerModel(
      id: json['id'] as int,
      customerCode: json['customerCode'] ?? '',
      name: json['name'] ?? '',
      taxNumber: json['taxNumber'] ?? '',
      description: json['description'] as String?,
      observation: json['observation'] as String?,
      person: PersonModel.fromJson(json['person'] as Map<String, dynamic>),
      salesPerson: json['salesPerson'] != null
          ? EmployeeSingleModel.fromJson(json['salesPerson'] as Map<String, dynamic>)
          : null,
    );
  }

  /// Nombre completo derivado de la persona
  String get fullName =>
      '${person.firstNameDad} ${person.lastNameDad}'.trim();
}
