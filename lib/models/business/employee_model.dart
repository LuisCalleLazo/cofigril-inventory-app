import 'package:cofigril_app/models/user/person_model.dart';

class EmployeeModel {
  final int id;
  final String position;
  final String departament;
  final DateTime hireDate;
  final PersonModel person;

  EmployeeModel({
    required this.id,
    required this.position,
    required this.departament,
    required this.hireDate,
    required this.person,
  });

  factory EmployeeModel.fromJson(Map<String, dynamic> json) {
    return EmployeeModel(
      id: json['id'] as int,
      position: json['position'] ?? '',
      departament: json['departament'] ?? '',
      hireDate: json['hireDate'] != null
          ? DateTime.tryParse(json['hireDate'].toString()) ?? DateTime.now()
          : DateTime.now(),
      person: PersonModel.fromJson(json['person'] as Map<String, dynamic>),
    );
  }

  /// Nombre completo del empleado
  String get fullName =>
      '${person.firstNameDad} ${person.firstNameMom} ${person.lastNameDad} ${person.lastNameMom}'
          .trim();
}

class EmployeeSingleModel {
  final int id;
  final String position;
  final String departament;
  final DateTime hireDate;

  EmployeeSingleModel({
    required this.id,
    required this.position,
    required this.departament,
    required this.hireDate,
  });

  factory EmployeeSingleModel.fromJson(Map<String, dynamic> json) {
    return EmployeeSingleModel(
      id: json['id'] as int,
      position: json['position'] ?? '',
      departament: json['departament'] ?? '',
      hireDate: json['hireDate'] != null
          ? DateTime.tryParse(json['hireDate'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}
