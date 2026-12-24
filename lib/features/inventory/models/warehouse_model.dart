import 'package:equatable/equatable.dart';

import '../../../core/helpers/helpers.dart';

/// المخزن — رد `GET/POST/PUT warehouses/{id}` وعنصر `GET warehouses`.
///
/// ⚠️ المخزن الموقوف بيرجع في كل القوايم — اختيارات الإضافة (عقد / فاتورة)
/// هي اللي بتشيله.
class Warehouse extends Equatable {
  final int id;
  final String name;
  final String? location;
  final bool isActive;
  final DateTime? createdAt;

  const Warehouse({
    required this.id,
    this.name = '',
    this.location,
    this.isActive = true,
    this.createdAt,
  });

  factory Warehouse.fromJson(Map<String, dynamic> json) => Warehouse(
    id: AppJson.toInt(json['id']) ?? 0,
    name: AppJson.string(json['name']) ?? '',
    location: AppJson.string(json['location']),
    isActive: AppJson.toBool(json['isActive']) ?? true,
    createdAt: AppFormat.parseDate(json['createdAt']),
  );

  Warehouse copyWith({String? name, String? location, bool? isActive}) =>
      Warehouse(
        id: id,
        name: name ?? this.name,
        location: location ?? this.location,
        isActive: isActive ?? this.isActive,
        createdAt: createdAt,
      );

  @override
  List<Object?> get props => [id, name, location, isActive, createdAt];
}

/// مخزن في `GET warehouses/summary` بأرقامه.
///
/// للمندوب: المشتريات والمبيعات والتكلفة والربح نشاطه هو بس، بينما
/// [availableQuantity] و[stockValue] أرقام المخزن كله.
class WarehouseSummary extends Equatable {
  final Warehouse warehouse;

  /// نص عربي جاهز من السيرفر: "نشط" / "محدود" / "غير نشط".
  final String status;
  final num purchasedQuantity;

  /// صافي المباع (المباع − المرتجع).
  final num soldQuantity;
  final num availableQuantity;
  final num purchaseValue;

  /// قيمة المتاح بالتكلفة.
  final num stockValue;
  final num soldCost;

  /// الكمية المباعة × سعر البيع **الحالي** (مش السعر اللي اتباع بيه).
  final num salesValue;
  final num totalProfit;
  final num soldPercent;

  /// `soldPercent` 80 أو أكتر.
  final bool needsRestock;

  const WarehouseSummary({
    required this.warehouse,
    this.status = '',
    this.purchasedQuantity = 0,
    this.soldQuantity = 0,
    this.availableQuantity = 0,
    this.purchaseValue = 0,
    this.stockValue = 0,
    this.soldCost = 0,
    this.salesValue = 0,
    this.totalProfit = 0,
    this.soldPercent = 0,
    this.needsRestock = false,
  });

  factory WarehouseSummary.fromJson(Map<String, dynamic> json) =>
      WarehouseSummary(
        warehouse: Warehouse.fromJson(json),
        status: AppJson.string(json['status']) ?? '',
        purchasedQuantity: AppJson.toNum(json['purchasedQuantity']) ?? 0,
        soldQuantity: AppJson.toNum(json['soldQuantity']) ?? 0,
        availableQuantity: AppJson.toNum(json['availableQuantity']) ?? 0,
        purchaseValue: AppJson.toNum(json['purchaseValue']) ?? 0,
        stockValue: AppJson.toNum(json['stockValue']) ?? 0,
        soldCost: AppJson.toNum(json['soldCost']) ?? 0,
        salesValue: AppJson.toNum(json['salesValue']) ?? 0,
        totalProfit: AppJson.toNum(json['totalProfit']) ?? 0,
        soldPercent: AppJson.toNum(json['soldPercent']) ?? 0,
        needsRestock: AppJson.toBool(json['needsRestock']) ?? false,
      );

  int get id => warehouse.id;

  /// نسبة البيع من 0 لـ 1 (للـ progress).
  double get soldRatio => (soldPercent / 100).clamp(0, 1).toDouble();

  @override
  List<Object?> get props => [
    warehouse,
    status,
    purchasedQuantity,
    soldQuantity,
    availableQuantity,
    purchaseValue,
    stockValue,
    soldCost,
    salesValue,
    totalProfit,
    soldPercent,
    needsRestock,
  ];
}

/// مجموع كروت الـ KPI فوق ملخص المخازن (بيتحسب في التطبيق).
class WarehousesTotals extends Equatable {
  final num stockValue;
  final num availableQuantity;
  final num totalProfit;

  const WarehousesTotals({
    this.stockValue = 0,
    this.availableQuantity = 0,
    this.totalProfit = 0,
  });

  factory WarehousesTotals.of(List<WarehouseSummary> list) => WarehousesTotals(
    stockValue: list.fold<num>(0, (sum, w) => sum + w.stockValue),
    availableQuantity: list.fold<num>(0, (sum, w) => sum + w.availableQuantity),
    totalProfit: list.fold<num>(0, (sum, w) => sum + w.totalProfit),
  );

  @override
  List<Object?> get props => [stockValue, availableQuantity, totalProfit];
}

/// Body إضافة مخزن أو تعديله.
///
/// ⚠️ التعديل بيستبدل المخزن كله (من غير `location` بيتمسح، ومن غير
/// `isActive` بيبقى `true`) — فالتلات حقول بيتبعتوا دايماً.
class WarehouseFormRequest extends Equatable {
  final String name;
  final String location;
  final bool isActive;

  const WarehouseFormRequest({
    required this.name,
    this.location = '',
    this.isActive = true,
  });

  factory WarehouseFormRequest.from(Warehouse w, {bool? isActive}) =>
      WarehouseFormRequest(
        name: w.name,
        location: w.location ?? '',
        isActive: isActive ?? w.isActive,
      );

  static const int nameMaxLength = 200;
  static const int locationMaxLength = 500;

  Map<String, dynamic> toJson() {
    final location = this.location.trim();
    return {
      'name': name.trim(),
      'location': location.isEmpty ? null : location,
      'isActive': isActive,
    };
  }

  @override
  List<Object?> get props => [name, location, isActive];
}
