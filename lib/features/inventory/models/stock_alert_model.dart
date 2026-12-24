import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';

import '../../../core/helpers/helpers.dart';

/// مستوى المخزون — الحدود ثابتة في السيرفر على إجمالي الكمية في كل
/// المخازن: 0 نافد، أقل من 3 حرج، أقل من 5 مراقبة، وغير كده كافي.
enum StockLevel {
  outOfStock('OutOfStock'),
  critical('Critical'),
  needsMonitoring('NeedsMonitoring'),
  sufficient('Sufficient');

  const StockLevel(this.apiValue);

  final String apiValue;

  static StockLevel fromApi(dynamic value) {
    final v = value?.toString().toLowerCase();
    for (final level in values) {
      if (level.apiValue.toLowerCase() == v) return level;
    }
    return sufficient;
  }

  /// نفس الحدود للكمية في صف الجرد (0 أو أقل = نافد).
  static StockLevel ofQuantity(num quantity) {
    if (quantity <= 0) return outOfStock;
    if (quantity < 3) return critical;
    if (quantity < 5) return needsMonitoring;
    return sufficient;
  }

  String get label => 'stock_alerts.level.$name'.tr();
}

/// رصيد المنتج في مخزن واحد.
class WarehouseQuantity extends Equatable {
  final int warehouseId;
  final String warehouseName;
  final num quantity;

  const WarehouseQuantity({
    required this.warehouseId,
    this.warehouseName = '',
    this.quantity = 0,
  });

  factory WarehouseQuantity.fromJson(Map<String, dynamic> json) =>
      WarehouseQuantity(
        warehouseId: AppJson.toInt(json['warehouseId']) ?? 0,
        warehouseName: AppJson.string(json['warehouseName']) ?? '',
        quantity: AppJson.toNum(json['quantity']) ?? 0,
      );

  @override
  List<Object?> get props => [warehouseId, warehouseName, quantity];
}

/// تنبيه منتج (نشط بس).
class StockAlert extends Equatable {
  final int productId;
  final String productName;
  final num totalQuantity;
  final StockLevel level;

  /// فاضية = المنتج عمره ما دخل أي مخزن.
  final List<WarehouseQuantity> warehouseBreakdown;

  const StockAlert({
    required this.productId,
    this.productName = '',
    this.totalQuantity = 0,
    this.level = StockLevel.sufficient,
    this.warehouseBreakdown = const [],
  });

  factory StockAlert.fromJson(Map<String, dynamic> json) => StockAlert(
    productId: AppJson.toInt(json['productId']) ?? 0,
    productName: AppJson.string(json['productName']) ?? '',
    totalQuantity: AppJson.toNum(json['totalQuantity']) ?? 0,
    level: StockLevel.fromApi(json['level']),
    warehouseBreakdown: AppJson.list(
      json['warehouseBreakdown'],
      WarehouseQuantity.fromJson,
    ),
  );

  @override
  List<Object?> get props => [
    productId,
    productName,
    totalQuantity,
    level,
    warehouseBreakdown,
  ];
}

/// ⚠️ أرقام السيرفر **تراكمية** ومحسوبة دايماً على كل المنتجات:
/// `criticalCount` = النافد + الحرج، و`monitoringCount` = كل اللي مش كافي.
/// الـ getters المنفصلة هي اللي بتتعرض في الـ Chips.
class StockAlertsSummary extends Equatable {
  final int outOfStockCount;
  final int criticalCount;
  final int monitoringCount;

  const StockAlertsSummary({
    this.outOfStockCount = 0,
    this.criticalCount = 0,
    this.monitoringCount = 0,
  });

  factory StockAlertsSummary.fromJson(Map<String, dynamic> json) =>
      StockAlertsSummary(
        outOfStockCount: AppJson.toInt(json['outOfStockCount']) ?? 0,
        criticalCount: AppJson.toInt(json['criticalCount']) ?? 0,
        monitoringCount: AppJson.toInt(json['monitoringCount']) ?? 0,
      );

  /// الرقم على أيقونة التنبيهات (النافد + الحرج).
  int get badgeCount => criticalCount;

  /// العدد المنفصل لكل مستوى (مش التراكمي).
  int countOf(StockLevel level) => switch (level) {
    StockLevel.outOfStock => outOfStockCount,
    StockLevel.critical => criticalCount - outOfStockCount,
    StockLevel.needsMonitoring => monitoringCount - criticalCount,
    StockLevel.sufficient => 0,
  };

  @override
  List<Object?> get props => [outOfStockCount, criticalCount, monitoringCount];
}

/// رد `inventory/alerts`: الترتيب الأخطر الأول، وبعدين الأقل كمية.
class StockAlertsResponse extends Equatable {
  final StockAlertsSummary summary;
  final List<StockAlert> alerts;

  const StockAlertsResponse({
    this.summary = const StockAlertsSummary(),
    this.alerts = const [],
  });

  factory StockAlertsResponse.fromJson(Map<String, dynamic> json) =>
      StockAlertsResponse(
        summary: StockAlertsSummary.fromJson(
          AppJson.map(json['summary']) ?? {},
        ),
        alerts: AppJson.list(json['alerts'], StockAlert.fromJson),
      );

  /// [level] = `null` → كل اللي مش كافي.
  List<StockAlert> filtered(StockLevel? level) => level == null
      ? alerts.where((a) => a.level != StockLevel.sufficient).toList()
      : alerts.where((a) => a.level == level).toList();

  StockAlert? ofProduct(int productId) {
    for (final a in alerts) {
      if (a.productId == productId) return a;
    }
    return null;
  }

  @override
  List<Object?> get props => [summary, alerts];
}
