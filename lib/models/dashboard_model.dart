double _d(dynamic v) => (v as num?)?.toDouble() ?? 0.0;

List<T> _list<T>(dynamic json, T Function(Map<String, dynamic>) fromJson) =>
    (json as List<dynamic>?)
        ?.map((e) => fromJson(e as Map<String, dynamic>))
        .toList() ??
    [];

class DashboardMetricsModel {
  final DateTime? startDate;
  final DateTime? endDate;
  final String period;

  /// DIA, SEMANA o MES
  final String granularity;

  final int totalCustomers;
  final int totalProducts;
  final double totalSalesAmount;
  final double totalPurchasesAmount;
  final int salesCount;

  final List<PeriodAmountModel> salesByPeriod;
  final List<ProductSalesModel> topProducts;
  final List<ShareModel> salesShareByProduct;
  final List<ShareModel> salesShareByCustomer;

  final List<LastWeekSalesModel> lastWeekSales;
  final List<StockProductModel> stockProducts;

  DashboardMetricsModel({
    this.startDate,
    this.endDate,
    this.period = '',
    this.granularity = 'DIA',
    required this.totalCustomers,
    required this.totalProducts,
    required this.totalSalesAmount,
    required this.totalPurchasesAmount,
    this.salesCount = 0,
    this.salesByPeriod = const [],
    this.topProducts = const [],
    this.salesShareByProduct = const [],
    this.salesShareByCustomer = const [],
    required this.lastWeekSales,
    required this.stockProducts,
  });

  factory DashboardMetricsModel.fromJson(Map<String, dynamic> json) {
    return DashboardMetricsModel(
      startDate: json['startDate'] != null
          ? DateTime.parse(json['startDate'] as String)
          : null,
      endDate: json['endDate'] != null
          ? DateTime.parse(json['endDate'] as String)
          : null,
      period: json['period'] as String? ?? '',
      granularity: json['granularity'] as String? ?? 'DIA',
      totalCustomers: json['totalCustomers'] as int? ?? 0,
      totalProducts: json['totalProducts'] as int? ?? 0,
      totalSalesAmount: _d(json['totalSalesAmount']),
      totalPurchasesAmount: _d(json['totalPurchasesAmount']),
      salesCount: json['salesCount'] as int? ?? 0,
      salesByPeriod: _list(json['salesByPeriod'], PeriodAmountModel.fromJson),
      topProducts: _list(json['topProducts'], ProductSalesModel.fromJson),
      salesShareByProduct: _list(
        json['salesShareByProduct'],
        ShareModel.fromJson,
      ),
      salesShareByCustomer: _list(
        json['salesShareByCustomer'],
        ShareModel.fromJson,
      ),
      lastWeekSales: _list(json['lastWeekeSales'], LastWeekSalesModel.fromJson),
      stockProducts: _list(json['stockProducts'], StockProductModel.fromJson),
    );
  }
}

/// Barra del histograma
class PeriodAmountModel {
  final DateTime start;
  final String label;
  final double sales;
  final double purchases;

  PeriodAmountModel({
    required this.start,
    required this.label,
    required this.sales,
    required this.purchases,
  });

  factory PeriodAmountModel.fromJson(Map<String, dynamic> json) =>
      PeriodAmountModel(
        start: DateTime.parse(json['start'] as String),
        label: json['label'] as String? ?? '',
        sales: _d(json['sales']),
        purchases: _d(json['purchases']),
      );
}

class ProductSalesModel {
  final int productId;
  final String product;

  /// Color del producto ("#RRGGBB"), o null si no tiene
  final String? color;
  final double quantity;
  final String unitMeasure;
  final double amount;

  ProductSalesModel({
    required this.productId,
    required this.product,
    this.color,
    required this.quantity,
    required this.unitMeasure,
    required this.amount,
  });

  factory ProductSalesModel.fromJson(Map<String, dynamic> json) =>
      ProductSalesModel(
        productId: json['productId'] as int? ?? 0,
        product: json['product'] as String? ?? '',
        color: json['color'] as String?,
        quantity: _d(json['quantity']),
        unitMeasure: json['unitMeasure'] as String? ?? '',
        amount: _d(json['amount']),
      );
}

/// Porción de un gráfico de pastel
class ShareModel {
  final String label;
  final double amount;

  /// 0..1
  final double share;

  /// Color del producto ("#RRGGBB"); null en clientes, "OTROS" o sin color
  final String? color;

  ShareModel({
    required this.label,
    required this.amount,
    required this.share,
    this.color,
  });

  bool get isOther => label == 'OTROS';

  factory ShareModel.fromJson(Map<String, dynamic> json) => ShareModel(
    label: json['label'] as String? ?? '',
    amount: _d(json['amount']),
    share: _d(json['share']),
    color: json['color'] as String?,
  );
}

class StockProductModel {
  final String product;

  /// Color del producto ("#RRGGBB"), o null si no tiene
  final String? color;
  final double stock;
  final String unitMeasure;

  StockProductModel({
    required this.product,
    this.color,
    required this.stock,
    required this.unitMeasure,
  });

  factory StockProductModel.fromJson(Map<String, dynamic> json) =>
      StockProductModel(
        product: json['product'] as String? ?? '',
        color: json['color'] as String?,
        stock: _d(json['stock']),
        unitMeasure: json['unitMeasure'] as String? ?? '',
      );
}

class LastWeekSalesModel {
  final DateTime? date;
  final String customerName;
  final String product;
  final double saleAmount;
  final bool isPending;

  LastWeekSalesModel({
    this.date,
    required this.customerName,
    required this.product,
    required this.saleAmount,
    required this.isPending,
  });

  factory LastWeekSalesModel.fromJson(Map<String, dynamic> json) =>
      LastWeekSalesModel(
        date: json['date'] != null
            ? DateTime.parse(json['date'] as String)
            : null,
        customerName: json['customerName'] as String? ?? '',
        product: json['product'] as String? ?? '',
        saleAmount: _d(json['saleAmount']),
        isPending: json['isPending'] as bool? ?? true,
      );
}
