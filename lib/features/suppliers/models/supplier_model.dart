import 'package:equatable/equatable.dart';

import '../../../core/helpers/helpers.dart';
import '../../../core/params/params.dart';

/// بيانات المورد الأساسية — رد `GET/POST/PUT suppliers/{id}`.
class Supplier extends Equatable {
  final int id;
  final String fullName;
  final String phoneNumber;
  final String address;

  const Supplier({
    required this.id,
    this.fullName = '',
    this.phoneNumber = '',
    this.address = '',
  });

  factory Supplier.fromJson(Map<String, dynamic> json) => Supplier(
    id: AppJson.toInt(json['id']) ?? 0,
    fullName: AppJson.string(json['fullName']) ?? '',
    phoneNumber: AppJson.string(json['phoneNumber']) ?? '',
    address: AppJson.string(json['address']) ?? '',
  );

  @override
  List<Object?> get props => [id, fullName, phoneNumber, address];
}

/// مورد في `GET suppliers` — الأرقام للمندوب حسابه هو بس مع المورد.
class SupplierListItem extends Equatable {
  final Supplier supplier;

  /// أكتر صنف اتورّد. `null` لو مفيش فواتير.
  final String? goods;
  final num quantity;

  /// متوسط تقريبي للعرض بس.
  final num unitPrice;
  final num totalAmount;
  final num paidAmount;
  final num remainingAmount;

  /// `null` لو مفيش فواتير.
  final DateTime? lastSupplyDate;

  const SupplierListItem({
    required this.supplier,
    this.goods,
    this.quantity = 0,
    this.unitPrice = 0,
    this.totalAmount = 0,
    this.paidAmount = 0,
    this.remainingAmount = 0,
    this.lastSupplyDate,
  });

  factory SupplierListItem.fromJson(Map<String, dynamic> json) =>
      SupplierListItem(
        supplier: Supplier.fromJson(json),
        goods: AppJson.string(json['goods']),
        quantity: AppJson.toNum(json['quantity']) ?? 0,
        unitPrice: AppJson.toNum(json['unitPrice']) ?? 0,
        totalAmount: AppJson.toNum(json['totalAmount']) ?? 0,
        paidAmount: AppJson.toNum(json['paidAmount']) ?? 0,
        remainingAmount: AppJson.toNum(json['remainingAmount']) ?? 0,
        lastSupplyDate: AppFormat.parseDate(json['lastSupplyDate']),
      );

  int get id => supplier.id;

  /// نسبة المدفوع من 0 لـ 1.
  double get paidRatio {
    if (totalAmount <= 0) return 0;
    return (paidAmount / totalAmount).clamp(0, 1).toDouble();
  }

  @override
  List<Object?> get props => [
    supplier,
    goods,
    quantity,
    unitPrice,
    totalAmount,
    paidAmount,
    remainingAmount,
    lastSupplyDate,
  ];
}

/// مجموع كل الموردين (مش الصفحة بس). للمندوب: حسابه هو بس.
class SuppliersSummary extends Equatable {
  final num totalPurchases;
  final num totalPaid;
  final num totalRemaining;

  const SuppliersSummary({
    this.totalPurchases = 0,
    this.totalPaid = 0,
    this.totalRemaining = 0,
  });

  factory SuppliersSummary.fromJson(Map<String, dynamic> json) =>
      SuppliersSummary(
        totalPurchases: AppJson.toNum(json['totalPurchases']) ?? 0,
        totalPaid: AppJson.toNum(json['totalPaid']) ?? 0,
        totalRemaining: AppJson.toNum(json['totalRemaining']) ?? 0,
      );

  @override
  List<Object?> get props => [totalPurchases, totalPaid, totalRemaining];
}

/// رد `GET suppliers`: ⚠️ الصفحة جوه `items` مش في الـ root.
class SuppliersPage extends Equatable {
  final SuppliersSummary summary;
  final PaginatedResponse<SupplierListItem> items;

  const SuppliersPage({required this.summary, required this.items});

  factory SuppliersPage.fromJson(Map<String, dynamic> json) => SuppliersPage(
    summary: SuppliersSummary.fromJson(AppJson.map(json['summary']) ?? {}),
    items: PaginatedResponse<SupplierListItem>.fromJson(
      json['items'],
      SupplierListItem.fromJson,
    ),
  );

  @override
  List<Object?> get props => [summary, items];
}

/// Body إضافة مورد أو تعديله — التلات حقول مطلوبين.
class SupplierFormRequest extends Equatable {
  final String fullName;
  final String phoneNumber;
  final String address;

  const SupplierFormRequest({
    required this.fullName,
    required this.phoneNumber,
    required this.address,
  });

  Map<String, dynamic> toJson() => {
    'fullName': fullName.trim(),
    'phoneNumber': phoneNumber.trim(),
    'address': address.trim(),
  };

  @override
  List<Object?> get props => [fullName, phoneNumber, address];
}
