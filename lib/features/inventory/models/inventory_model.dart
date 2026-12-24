import 'package:equatable/equatable.dart';

import '../../../core/helpers/helpers.dart';

/// فلتر الكمية في الجرد (الـ SegmentedButton): الكل / متاح / نفد.
enum InventoryStockFilter { all, available, unavailable }

/// فلاتر `warehouses/inventory` و`inventory/totals` — نفس الفلاتر للاتنين.
class InventoryFilter extends Equatable {
  /// `null` = كل المخازن.
  final int? warehouseId;
  final String? warehouseName;
  final InventoryStockFilter stock;

  const InventoryFilter({
    this.warehouseId,
    this.warehouseName,
    this.stock = InventoryStockFilter.all,
  });

  bool get isEmpty => warehouseId == null && stock == InventoryStockFilter.all;

  /// [search] في اسم المنتج بس.
  Map<String, dynamic> toQuery({String search = ''}) => {
    'warehouseId': ?warehouseId,
    if (search.trim().isNotEmpty) 'search': search.trim(),
    if (stock == InventoryStockFilter.available) 'onlyAvailable': true,
    if (stock == InventoryStockFilter.unavailable) 'onlyUnavailable': true,
  };

  InventoryFilter copyWith({InventoryStockFilter? stock}) => InventoryFilter(
    warehouseId: warehouseId,
    warehouseName: warehouseName,
    stock: stock ?? this.stock,
  );

  InventoryFilter withWarehouse(int? id, {String? name}) =>
      InventoryFilter(warehouseId: id, warehouseName: name, stock: stock);

  @override
  List<Object?> get props => [warehouseId, stock];
}

/// صف في الجرد = منتج واحد في مخزن واحد (المنتج اللي في مخزنين بيظهر في
/// صفين).
class InventoryRow extends Equatable {
  final int productId;
  final String productName;
  final int warehouseId;
  final String warehouseName;
  final num purchasedQuantity;
  final num soldQuantity;

  /// الرصيد = المتاح. decimal (ممكن يبقى كسور).
  final num availableQuantity;

  /// متوسط تكلفة الموجود فعلاً في المخزن ده (FIFO) — ممكن يختلف عن سعر
  /// الكتالوج ومن مخزن لمخزن.
  final num purchasePrice;

  /// سعر البيع الحالي.
  final num sellingPrice;
  final num marginPercent;
  final num stockValue;
  final num soldCost;
  final num salesValue;

  /// ممكن يبقى سالب.
  final num totalProfit;

  /// ملاحظات فواتير الشراء مفصولة بـ "; ".
  final String? notes;

  const InventoryRow({
    required this.productId,
    required this.warehouseId,
    this.productName = '',
    this.warehouseName = '',
    this.purchasedQuantity = 0,
    this.soldQuantity = 0,
    this.availableQuantity = 0,
    this.purchasePrice = 0,
    this.sellingPrice = 0,
    this.marginPercent = 0,
    this.stockValue = 0,
    this.soldCost = 0,
    this.salesValue = 0,
    this.totalProfit = 0,
    this.notes,
  });

  // `serialNumbers` دايماً null — مش بيتقري.
  factory InventoryRow.fromJson(Map<String, dynamic> json) => InventoryRow(
    productId: AppJson.toInt(json['productId']) ?? 0,
    productName: AppJson.string(json['productName']) ?? '',
    warehouseId: AppJson.toInt(json['warehouseId']) ?? 0,
    warehouseName: AppJson.string(json['warehouseName']) ?? '',
    purchasedQuantity: AppJson.toNum(json['purchasedQuantity']) ?? 0,
    soldQuantity: AppJson.toNum(json['soldQuantity']) ?? 0,
    availableQuantity: AppJson.toNum(json['availableQuantity']) ?? 0,
    purchasePrice: AppJson.toNum(json['purchasePrice']) ?? 0,
    sellingPrice: AppJson.toNum(json['sellingPrice']) ?? 0,
    marginPercent: AppJson.toNum(json['marginPercent']) ?? 0,
    stockValue: AppJson.toNum(json['stockValue']) ?? 0,
    soldCost: AppJson.toNum(json['soldCost']) ?? 0,
    salesValue: AppJson.toNum(json['salesValue']) ?? 0,
    totalProfit: AppJson.toNum(json['totalProfit']) ?? 0,
    notes: AppJson.string(json['notes']),
  );

  /// مفتاح الصف (المنتج + المخزن).
  String get key => '$productId-$warehouseId';

  /// الملاحظات سطر سطر.
  List<String> get notesList => (notes ?? '')
      .split(';')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList();

  @override
  List<Object?> get props => [
    productId,
    productName,
    warehouseId,
    warehouseName,
    purchasedQuantity,
    soldQuantity,
    availableQuantity,
    purchasePrice,
    sellingPrice,
    marginPercent,
    stockValue,
    soldCost,
    salesValue,
    totalProfit,
    notes,
  ];
}

/// أرقام الإجماليات — لمخزن واحد أو للكل.
class InventoryTotals extends Equatable {
  /// عدد الصفوف (كل صف منتج في مخزن).
  final int productsCount;
  final num purchasedQuantity;
  final num soldQuantity;
  final num availableQuantity;
  final num stockValue;
  final num soldCost;
  final num salesValue;
  final num totalProfit;

  const InventoryTotals({
    this.productsCount = 0,
    this.purchasedQuantity = 0,
    this.soldQuantity = 0,
    this.availableQuantity = 0,
    this.stockValue = 0,
    this.soldCost = 0,
    this.salesValue = 0,
    this.totalProfit = 0,
  });

  factory InventoryTotals.fromJson(Map<String, dynamic> json) =>
      InventoryTotals(
        productsCount: AppJson.toInt(json['productsCount']) ?? 0,
        purchasedQuantity: AppJson.toNum(json['purchasedQuantity']) ?? 0,
        soldQuantity: AppJson.toNum(json['soldQuantity']) ?? 0,
        availableQuantity: AppJson.toNum(json['availableQuantity']) ?? 0,
        stockValue: AppJson.toNum(json['stockValue']) ?? 0,
        soldCost: AppJson.toNum(json['soldCost']) ?? 0,
        salesValue: AppJson.toNum(json['salesValue']) ?? 0,
        totalProfit: AppJson.toNum(json['totalProfit']) ?? 0,
      );

  @override
  List<Object?> get props => [
    productsCount,
    purchasedQuantity,
    soldQuantity,
    availableQuantity,
    stockValue,
    soldCost,
    salesValue,
    totalProfit,
  ];
}

/// رد `inventory/totals`: إجمالي كل مخزن، والإجمالي الكلي — محسوبين على
/// كل الصفوف المطابقة للفلاتر (مش الصفحة الحالية بس).
class InventoryTotalsResponse extends Equatable {
  final List<({int warehouseId, String warehouseName, InventoryTotals totals})>
  warehouses;
  final InventoryTotals grandTotal;

  const InventoryTotalsResponse({
    this.warehouses = const [],
    this.grandTotal = const InventoryTotals(),
  });

  factory InventoryTotalsResponse.fromJson(Map<String, dynamic> json) =>
      InventoryTotalsResponse(
        warehouses: AppJson.list(
          json['warehouses'],
          (w) => (
            warehouseId: AppJson.toInt(w['warehouseId']) ?? 0,
            warehouseName: AppJson.string(w['warehouseName']) ?? '',
            totals: InventoryTotals.fromJson(AppJson.map(w['totals']) ?? {}),
          ),
        ),
        grandTotal: InventoryTotals.fromJson(
          AppJson.map(json['grandTotal']) ?? {},
        ),
      );

  @override
  List<Object?> get props => [warehouses, grandTotal];
}
