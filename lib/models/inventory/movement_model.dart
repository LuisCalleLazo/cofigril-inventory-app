class MovementModel {
  final int id;
  final int number;
  final String reason;
  final String documentDate;
  final String refMovement;
  final String folder;
  final String voucherType;
  final String employee;

  MovementModel({
    required this.id,
    required this.number,
    required this.reason,
    required this.documentDate,
    required this.voucherType,
    required this.employee,
    required this.refMovement,
    required this.folder,
  });

  factory MovementModel.fromJson(Map<String, dynamic> json) {
    return MovementModel(
      id: json['id'] as int,
      number: json['number'] as int,
      reason: json['reason'] as String,
      documentDate: json['documentDate'] as String,
      voucherType: json['voucherType'] as String,
      employee: json['employee'] as String,
      refMovement: json['refMovement'],
      folder: json['folder'],
    );
  }
}
