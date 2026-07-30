// Modelo de DropdownOption para endpoints /list
class DropdownOptionModel {
  final int id;
  final String name;

  DropdownOptionModel({required this.id, required this.name});

  factory DropdownOptionModel.fromJson(Map<String, dynamic> json) {
    return DropdownOptionModel(
      id: json['id'] as int,
      name: json['name'] as String,
    );
  }
}
