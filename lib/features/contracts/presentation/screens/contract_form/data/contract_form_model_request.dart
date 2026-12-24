import 'package:equatable/equatable.dart';

import '../../../../../../core/enum/app_enums.dart';
import '../../../../../../core/helpers/helpers.dart';

/// صنف في عقد من المخزن: السيرفر بيخصم من المخزن وبيحسب التكلفة.
class WarehouseItemRequest extends Equatable {
  final int productId;
  final int warehouseId;
  final num quantity;

  const WarehouseItemRequest({
    required this.productId,
    required this.warehouseId,
    required this.quantity,
  });

  Map<String, dynamic> toJson() => {
    'productId': productId,
    'warehouseId': warehouseId,
    'quantity': quantity,
  };

  @override
  List<Object?> get props => [productId, warehouseId, quantity];
}

/// جسم إنشاء/تعديل العقد من المخزن. العقد المباشر ليه request لوحده
/// (`DirectContractRequest`).
class ContractFormRequest extends Equatable {
  final int clientId;
  final PaymentType paymentType;
  final List<WarehouseItemRequest> warehouseItems;

  final DateTime dateOfSale;
  final num cashPrice;

  /// الآجل: المقدم. الكاش: المدفوع دلوقتي (الباقي قسط واحد من غير فوايد).
  final num downPayment;

  // ─── الآجل بس (السيرفر بيتجاهلها في الكاش) ───────────────────
  final num profitRate;
  final int installmentsCount;
  final num installmentAmount;
  final bool isCustomInstallmentAmount;
  final PaymentFrequency paymentFrequency;

  /// الآجل: أول قسط. الكاش: تاريخ تحصيل الباقي.
  final DateTime firstInstallmentDate;

  final int? treasuryId;

  /// للأدمن بس — `0` = الإدارة، و`null` = مش بيتبعت (المندوب السيرفر
  /// بيحطه هو).
  final int? representativeId;

  /// `null`: في الإنشاء = النسبة الافتراضية للمندوب، وفي التعديل = سيب
  /// النسبة الحالية.
  final num? representativeCommissionPercent;
  final String? notes;

  const ContractFormRequest({
    required this.clientId,
    required this.paymentType,
    this.warehouseItems = const [],
    required this.dateOfSale,
    required this.cashPrice,
    required this.downPayment,
    this.profitRate = 0,
    this.installmentsCount = 0,
    this.installmentAmount = 0,
    this.isCustomInstallmentAmount = false,
    this.paymentFrequency = PaymentFrequency.monthly,
    required this.firstInstallmentDate,
    this.treasuryId,
    this.representativeId,
    this.representativeCommissionPercent,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    final isCash = paymentType.isCash;

    return {
      'clientId': clientId,
      'paymentType': paymentType.apiValue,
      'items': [for (final item in warehouseItems) item.toJson()],
      'dateOfSale': AppFormat.apiDateTime(dateOfSale),
      'cashPrice': cashPrice,
      'downPayment': downPayment,
      // الحقول دي مش nullable في الـ API، فبتتبعت بقيم افتراضية في الكاش.
      'profitRate': isCash ? 0 : profitRate,
      'installmentsCount': isCash ? 0 : installmentsCount,
      'installmentAmount': isCash ? 0 : installmentAmount,
      'isCustomInstallmentAmount': !isCash && isCustomInstallmentAmount,
      'paymentFrequency':
          (isCash ? PaymentFrequency.monthly : paymentFrequency).apiValue,
      'firstInstallmentDate': AppFormat.apiDateTime(firstInstallmentDate),
      'treasuryId': ?treasuryId,
      'representativeId': ?representativeId,
      'representativeCommissionPercent': ?representativeCommissionPercent,
      'notes': ?notes,
    };
  }

  @override
  List<Object?> get props => [
    clientId,
    paymentType,
    warehouseItems,
    dateOfSale,
    cashPrice,
    downPayment,
    profitRate,
    installmentsCount,
    installmentAmount,
    isCustomInstallmentAmount,
    paymentFrequency,
    firstInstallmentDate,
    treasuryId,
    representativeId,
    representativeCommissionPercent,
    notes,
  ];
}

/// رد الحفظ — محتاجين منه رقم العقد عشان نفتح التفاصيل.
class ContractSaveResult extends Equatable {
  /// `0` لو الرد مفيهوش رقم.
  final int id;
  final int? clientId;
  final ContractStatus status;

  const ContractSaveResult({
    required this.id,
    this.clientId,
    this.status = ContractStatus.unknown,
  });

  factory ContractSaveResult.fromJson(Map<String, dynamic> json) =>
      ContractSaveResult(
        id: AppJson.toInt(json['id']) ?? 0,
        clientId: AppJson.toInt(json['clientId']),
        status: ContractStatus.fromApi(json['status']),
      );

  ContractSaveResult copyWith({int? id, int? clientId}) => ContractSaveResult(
    id: id ?? this.id,
    clientId: clientId ?? this.clientId,
    status: status,
  );

  @override
  List<Object?> get props => [id, clientId, status];
}
