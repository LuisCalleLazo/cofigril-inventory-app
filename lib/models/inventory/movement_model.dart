class MovementModel {
  final int id;
  final int number;
  final String reason;
  final String documentDate;
  final String refMovement;
  final String folder;
  final String voucherType;
  final String employee;
  final String warehouse;
  final double quantity;
  final double totalAmount;
  final bool isActive;

  MovementModel({
    required this.id,
    required this.number,
    required this.reason,
    required this.documentDate,
    required this.voucherType,
    required this.employee,
    required this.refMovement,
    required this.folder,
    required this.warehouse,
    required this.quantity,
    required this.totalAmount,
    required this.isActive,
  });

  factory MovementModel.fromJson(Map<String, dynamic> json) {
    return MovementModel(
      id: _toInt(json['id']),
      number: _toInt(json['number']),
      reason: _toString(json['reason']),
      documentDate: _toString(json['documentDate']),
      voucherType: _toString(json['voucherType']),
      employee: _toString(json['employee']),
      refMovement: _toString(json['refMovement']),
      folder: _toString(json['folder']),
      warehouse: _toString(json['warehouse']),
      quantity: _toDouble(json['quantity']),
      totalAmount: _toDouble(json['totalAmount']),
      isActive: _toBool(json['isActive']),
    );
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }

  static bool _toBool(dynamic value) {
    if (value == null) return false;
    if (value is bool) return value;
    if (value is num) return value != 0;

    if (value is String) {
      return value.toLowerCase() == 'true' || value == '1';
    }

    return false;
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0.0;
  }

  static String _toString(dynamic value) {
    if (value == null) return '';
    return value.toString();
  }
}
