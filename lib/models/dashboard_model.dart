class DashboardMetricsModel {
  final int totalCustomers;
  final int totalProducts;
  final double totalSalesAmount;
  final double totalPurchasesAmount;
  final List<LastWeekSalesModel> lastWeekSales;
  final List<StockProductModel> stockProducts;

  DashboardMetricsModel({
    required this.totalCustomers,
    required this.totalProducts,
    required this.totalSalesAmount,
    required this.totalPurchasesAmount,
    required this.lastWeekSales,
    required this.stockProducts,
  });

  factory DashboardMetricsModel.fromJson(Map<String, dynamic> json) {
    return DashboardMetricsModel(
      totalCustomers: json['totalCustomers'] as int? ?? 0,
      totalProducts: json['totalProducts'] as int? ?? 0,
      totalSalesAmount: (json['totalSalesAmount'] as num?)?.toDouble() ?? 0.0,
      totalPurchasesAmount:
          (json['totalPurchasesAmount'] as num?)?.toDouble() ?? 0.0,
      lastWeekSales:
          (json['lastWeekeSales'] as List<dynamic>?)
              ?.map((e) => LastWeekSalesModel.fromJson(e))
              .toList() ??
          [],
      stockProducts:
          (json['stockProducts'] as List<dynamic>?)
              ?.map((e) => StockProductModel.fromJson(e))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalCustomers': totalCustomers,
      'totalProducts': totalProducts,
      'totalSalesAmount': totalSalesAmount,
      'totalPurchasesAmount': totalPurchasesAmount,
      'lastWeekeSales': lastWeekSales.map((e) => e.toJson()).toList(),
      'stockProducts': stockProducts.map((e) => e.toJson()).toList(),
    };
  }
}

class StockProductModel {
  final String product;
  final double stock;
  final String unitMeasure;

  StockProductModel({
    required this.product,
    required this.stock,
    required this.unitMeasure,
  });

  factory StockProductModel.fromJson(Map<String, dynamic> json) {
    return StockProductModel(
      product: json['product'] as String? ?? '',
      stock: (json['stock'] as num?)?.toDouble() ?? 0.0,
      unitMeasure: json['unitMeasure'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'product': product, 'stock': stock, 'unitMeasure': unitMeasure};
  }
}

class LastWeekSalesModel {
  final String customerName;
  final String product;
  final double saleAmount;
  final bool isPending;

  LastWeekSalesModel({
    required this.customerName,
    required this.product,
    required this.saleAmount,
    required this.isPending,
  });

  factory LastWeekSalesModel.fromJson(Map<String, dynamic> json) {
    return LastWeekSalesModel(
      customerName: json['customerName'] as String? ?? '',
      product: json['product'] as String? ?? '',
      saleAmount: (json['saleAmount'] as num?)?.toDouble() ?? 0.0,
      isPending: json['isPending'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'customerName': customerName,
      'product': product,
      'saleAmount': saleAmount,
      'isPending': isPending,
    };
  }
}
