class PersonModel {
  final int id;
  final String firstNameDad;
  final String firstNameMom;
  final String lastNameDad;
  final String lastNameMom;
  final String ci;
  final int phone;
  final int? telephone;
  final String? email;
  final String? address;
  final String country;
  final String city;

  PersonModel({
    required this.id,
    required this.firstNameDad,
    required this.firstNameMom,
    required this.lastNameDad,
    required this.lastNameMom,
    required this.ci,
    required this.phone,
    this.telephone,
    this.email,
    this.address,
    required this.country,
    required this.city,
  });

  factory PersonModel.fromJson(Map<String, dynamic> json) {
    return PersonModel(
      id: json['id'] as int,
      firstNameDad: json['firstNameDad'] ?? '',
      firstNameMom: json['firstNameMom'] ?? '',
      lastNameDad: json['lastNameDad'] ?? '',
      lastNameMom: json['lastNameMom'] ?? '',
      ci: json['ci'] ?? '',
      phone: json['phone'] as int? ?? 0,
      telephone: json['telephone'] as int?,
      email: json['email'] as String?,
      address: json['address'] as String?,
      country: json['country'] ?? 'BOL',
      city: json['city'] ?? 'LPZ',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstNameDad': firstNameDad,
      'firstNameMom': firstNameMom,
      'lastNameDad': lastNameDad,
      'lastNameMom': lastNameMom,
      'ci': ci,
      'phone': phone,
      'telephone': telephone,
      'email': email,
      'address': address,
      'country': country,
      'city': city,
    };
  }
}
