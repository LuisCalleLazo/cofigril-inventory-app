class HistoricMovementModel {
  final String historicId;
  final String reason;
  final String reasonUpdate;
  final String createdAt;
  final String createdUser;
  final String? updatedAt;
  final String? updatedUser;
  final String? deletedAt;
  final String? deletedUser;
  final bool isActive;

  HistoricMovementModel({
    required this.historicId,
    required this.reason,
    required this.reasonUpdate,
    required this.createdAt,
    required this.createdUser,
    required this.isActive,
    this.updatedAt,
    this.updatedUser,
    this.deletedAt,
    this.deletedUser,
  });

  factory HistoricMovementModel.fromJson(Map<String, dynamic> json) {
    return HistoricMovementModel(
      historicId: json['historicId'] as String? ?? '',
      reason: json['reason'] as String? ?? '',
      reasonUpdate: json['reasonUpdate'] as String? ?? '',
      createdAt: json['createdAt'] as String? ?? '',
      createdUser: json['createdUser'] as String? ?? '',
      updatedAt: json['updatedAt'] as String?,
      updatedUser: json['updatedUser'] as String?,
      deletedAt: json['deletedAt'] as String?,
      deletedUser: json['deletedUser'] as String?,
      isActive: json['isActive'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'historicId': historicId,
      'reason': reason,
      'reasonUpdate': reasonUpdate,
      'createdAt': createdAt,
      'createdUser': createdUser,
      'updatedAt': updatedAt,
      'updatedUser': updatedUser,
      'deletedAt': deletedAt,
      'deletedUser': deletedUser,
      'isActive': isActive,
    };
  }
}
