enum VoucherCategoryEnum {
  egress(0),
  income(1),
  transfer(2);

  final int value;

  const VoucherCategoryEnum(this.value);

  static VoucherCategoryEnum fromValue(int value) {
    return VoucherCategoryEnum.values.firstWhere(
      (e) => e.value == value,
      orElse: () => VoucherCategoryEnum.income,
    );
  }
}

class VoucherTypeModel {
  final int id;
  final String code;
  final String name;
  final VoucherCategoryEnum voucherCategory;
  final bool withDetails;

  VoucherTypeModel({
    required this.id,
    required this.code,
    required this.name,
    required this.voucherCategory,
    required this.withDetails,
  });

  factory VoucherTypeModel.fromJson(Map<String, dynamic> json) {
    return VoucherTypeModel(
      id: json['id'] ?? 0,
      code: json['code'] ?? '',
      name: json['name'] ?? '',
      voucherCategory: VoucherCategoryEnum.fromValue(
        json['voucherCategory'] ?? 1,
      ),
      withDetails: json['withDetails'] ?? true,
    );
  }
}
