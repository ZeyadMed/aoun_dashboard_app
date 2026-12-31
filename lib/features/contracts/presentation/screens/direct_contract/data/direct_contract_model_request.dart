import 'package:equatable/equatable.dart';

import '../../../../../../core/enum/app_enums.dart';
import '../../../../../../core/helpers/helpers.dart';
import '../../../../models/lookup_models.dart';

// ─────────────────────────────────────────────────────────────
// الـ lookups
// ─────────────────────────────────────────────────────────────

/// عميل في الاختيار: الاسم والموبايل (بيظهر hint).
class DirectClientOption extends Equatable {
  final int id;
  final String name;
  final String phone;

  const DirectClientOption({
    required this.id,
    required this.name,
    this.phone = '',
  });

  factory DirectClientOption.fromJson(Map<String, dynamic> json) =>
      DirectClientOption(
        id: AppJson.toInt(json['id']) ?? 0,
        name: AppJson.string(json['fullName'] ?? json['name']) ?? '',
        phone: AppJson.string(json['phoneNumber'] ?? json['phone']) ?? '',
      );

  @override
  List<Object?> get props => [id, name, phone];
}

/// القوايم الأربعة بتاعة العقد المباشر.
///
/// بتتحمّل مع بعض ومش all-or-nothing: اللي يفشل بيرجع فاضي. الخزن
/// بتتعرض زي ما السيرفر رجّعها (هو اللي بيفلتر حسب المستخدم).
class DirectContractLookups extends Equatable {
  final List<DirectClientOption> clients;
  final List<TreasuryLookup> treasuries;

  /// من غير "الإدارة" — الإدارة = مفيش مندوب (`null`).
  final List<LookupItem> representatives;
  final List<LookupItem> suppliers;

  const DirectContractLookups({
    this.clients = const [],
    this.treasuries = const [],
    this.representatives = const [],
    this.suppliers = const [],
  });

  String? clientName(int? id) => _find(clients, id, (c) => c.id)?.name;

  String? treasuryName(int? id) => _find(treasuries, id, (t) => t.id)?.name;

  String? representativeName(int? id) =>
      _find(representatives, id, (r) => r.id)?.name;

  String? supplierName(int? id) => _find(suppliers, id, (s) => s.id)?.name;

  static T? _find<T>(List<T> list, int? id, int Function(T) idOf) {
    if (id == null) return null;
    for (final item in list) {
      if (idOf(item) == id) return item;
    }
    return null;
  }

  DirectContractLookups copyWith({
    List<DirectClientOption>? clients,
    List<TreasuryLookup>? treasuries,
    List<LookupItem>? representatives,
    List<LookupItem>? suppliers,
  }) => DirectContractLookups(
    clients: clients ?? this.clients,
    treasuries: treasuries ?? this.treasuries,
    representatives: representatives ?? this.representatives,
    suppliers: suppliers ?? this.suppliers,
  );

  @override
  List<Object?> get props => [clients, treasuries, representatives, suppliers];
}

// ─────────────────────────────────────────────────────────────
// أصناف العقد وفاتورة المورد
// ─────────────────────────────────────────────────────────────

/// صنف في العقد المباشر — نص حر، مالوش علاقة بالمخزن.
class DirectContractItem extends Equatable {
  final String productName;
  final num purchasePrice;
  final num quantity;

  const DirectContractItem({
    this.productName = '',
    this.purchasePrice = 0,
    this.quantity = 1,
  });

  static const DirectContractItem empty = DirectContractItem();

  bool get hasName => productName.trim().isNotEmpty;

  num get total => purchasePrice * quantity;

  Map<String, dynamic> toJson() => {
    'productName': productName.trim(),
    'purchasePrice': purchasePrice,
    'quantity': quantity,
  };

  @override
  List<Object?> get props => [productName, purchasePrice, quantity];
}

/// سطر في فاتورة المورد. الخصم **مبلغ ثابت للسطر كله** مش نسبة.
class SupplierInvoiceLine extends Equatable {
  final String productName;
  final num quantity;
  final num unitPrice;
  final num discountAmount;

  const SupplierInvoiceLine({
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    this.discountAmount = 0,
  });

  num get gross => quantity * unitPrice;

  /// `round2(max(0, qty × unitPrice − discount))`.
  double get net => AppFormat.round2(
    (gross - discountAmount) < 0 ? 0 : gross - discountAmount,
  );

  Map<String, dynamic> toJson() => {
    'productName': productName.trim(),
    'quantity': quantity,
    'unitPrice': unitPrice,
    'discountAmount': discountAmount,
  };

  @override
  List<Object?> get props => [productName, quantity, unitPrice, discountAmount];
}

/// فاتورة المورد قبل الحفظ — **مش بتتحفظ لوحدها أبداً**. بتتخزن في
/// الـ wizard وبتتبعت جوه body العقد (`supplierInvoice`) في نفس الطلب،
/// والسيرفر بيحفظ الاتنين في transaction واحدة.
class SupplierInvoiceDraft extends Equatable {
  final int supplierId;

  /// تاريخ بس (من غير وقت).
  final DateTime invoiceDate;
  final num paidAmount;

  /// `null` لو [paidAmount] = 0.
  final int? treasuryId;
  final String? notes;
  final List<SupplierInvoiceLine> items;

  const SupplierInvoiceDraft({
    required this.supplierId,
    required this.invoiceDate,
    required this.paidAmount,
    this.treasuryId,
    this.notes,
    required this.items,
  });

  double get subtotal =>
      AppFormat.round2(items.fold<num>(0, (sum, l) => sum + l.gross));

  double get discount =>
      AppFormat.round2(items.fold<num>(0, (sum, l) => sum + l.discountAmount));

  /// صافي الفاتورة = `round2(max(0, subtotal − discount))`.
  double get grandTotal {
    final total = subtotal - discount;
    return AppFormat.round2(total < 0 ? 0 : total);
  }

  double get remaining {
    final rest = grandTotal - paidAmount;
    return AppFormat.round2(rest < 0 ? 0 : rest);
  }

  Map<String, dynamic> toJson() => {
    'supplierId': supplierId,
    'invoiceDate': AppFormat.apiNoonUtc(invoiceDate),
    'paidAmount': paidAmount,
    'treasuryId': paidAmount > 0 ? treasuryId : null,
    'notes': notes,
    'items': [for (final item in items) item.toJson()],
  };

  @override
  List<Object?> get props => [
    supplierId,
    invoiceDate,
    paidAmount,
    treasuryId,
    notes,
    items,
  ];
}

// ─────────────────────────────────────────────────────────────
// الطلب والرد
// ─────────────────────────────────────────────────────────────

/// body إنشاء/تعديل العقد المباشر (POST و PUT نفس الشكل).
///
/// - الكاش مش بيبعت حقول الآجل خالص.
/// - `representativeId` الفاضي/0 بيتشال (0 بيخلي السيرفر يدوّر على مندوب #0).
/// - `supplierId` العقد = مورد الفاتورة لو فيه فاتورة (السيرفر بيرفض الاختلاف).
/// - `supplierInvoice` بيتشال لو مفيش draft، فالسيرفر بيسيب الفاتورة
///   المربوطة زي ما هي في التعديل.
class DirectContractRequest extends Equatable {
  final int clientId;
  final List<DirectContractItem> items;
  final PaymentType paymentType;
  final DateTime dateOfSale;
  final num cashPrice;
  final int treasuryId;

  /// الآجل: المقدم. الكاش: المدفوع. `null` → 0.
  final num? downPayment;

  // ─── الآجل بس ──────────────────────────────────────────────
  final num profitRate;
  final int installmentsCount;
  final num installmentAmount;
  final PaymentFrequency paymentFrequency;
  final bool isCustomInstallmentAmount;

  /// الآجل: أول قسط. الكاش: تاريخ تحصيل الباقي.
  final DateTime? firstInstallmentDate;

  final int? representativeId;

  /// بيتبعت بس لو [includeCommission] (أدمن + مندوب + قيمة رقمية).
  final num? representativeCommissionPercent;
  final bool includeCommission;
  final String? notes;
  final int? supplierId;
  final SupplierInvoiceDraft? supplierInvoice;

  const DirectContractRequest({
    required this.clientId,
    required this.items,
    required this.paymentType,
    required this.dateOfSale,
    required this.cashPrice,
    required this.treasuryId,
    this.downPayment,
    this.profitRate = 0,
    this.installmentsCount = 0,
    this.installmentAmount = 0,
    this.paymentFrequency = PaymentFrequency.monthly,
    this.isCustomInstallmentAmount = false,
    this.firstInstallmentDate,
    this.representativeId,
    this.representativeCommissionPercent,
    this.includeCommission = false,
    this.notes,
    this.supplierId,
    this.supplierInvoice,
  });

  Map<String, dynamic> toJson() {
    final isCash = paymentType.isCash;
    final invoice = supplierInvoice;
    final supplier = invoice?.supplierId ?? supplierId;
    final rep = representativeId;
    final commission = representativeCommissionPercent;
    final notesText = notes?.trim() ?? '';
    final firstDate = firstInstallmentDate;

    return {
      'clientId': clientId,
      'items': [for (final item in items) item.toJson()],
      'paymentType': paymentType.apiCode,
      'dateOfSale': AppFormat.apiNoonUtc(dateOfSale),
      'cashPrice': cashPrice,
      'treasuryId': treasuryId,
      'downPayment': downPayment ?? 0,
      if (!isCash) ...{
        'profitRate': profitRate,
        'installmentsCount': installmentsCount,
        'installmentAmount': installmentAmount,
        'paymentFrequency': paymentFrequency.apiValue,
        if (isCustomInstallmentAmount) 'isCustomInstallmentAmount': true,
      },
      'firstInstallmentDate': ?(firstDate == null
          ? null
          : AppFormat.apiNoonUtc(firstDate)),
      if (rep != null && rep != 0) 'representativeId': rep,
      if (includeCommission && rep != null && rep != 0 && commission != null)
        'representativeCommissionPercent': commission,
      if (notesText.isNotEmpty) 'notes': notesText,
      if (supplier != null && supplier != 0) 'supplierId': supplier,
      if (invoice != null) 'supplierInvoice': invoice.toJson(),
    };
  }

  @override
  List<Object?> get props => [
    clientId,
    items,
    paymentType,
    dateOfSale,
    cashPrice,
    treasuryId,
    downPayment,
    profitRate,
    installmentsCount,
    installmentAmount,
    paymentFrequency,
    isCustomInstallmentAmount,
    firstInstallmentDate,
    representativeId,
    representativeCommissionPercent,
    includeCommission,
    notes,
    supplierId,
    supplierInvoice,
  ];
}

/// رد الحفظ: رقم العقد، ورقم فاتورة المورد لو اتعملت/اتعدّلت.
class DirectContractSaveResult extends Equatable {
  final int id;
  final int? clientId;
  final String? invoiceNumber;

  /// السيرفر رجّع عقد محفوظ من محاولة سابقة بنفس المفتاح — الطلب ده نفسه
  /// ماحفظش حاجة.
  final bool replayed;

  const DirectContractSaveResult({
    required this.id,
    this.clientId,
    this.invoiceNumber,
    this.replayed = false,
  });

  factory DirectContractSaveResult.fromJson(Map<String, dynamic> json) {
    final invoice = AppJson.map(json['supplierInvoice']);
    final number = AppJson.string(invoice?['invoiceNumber'])?.trim();
    return DirectContractSaveResult(
      id: AppJson.toInt(json['id']) ?? 0,
      clientId: AppJson.toInt(json['clientId']),
      invoiceNumber: number == null || number.isEmpty ? null : number,
      replayed: AppJson.toBool(json['replayed']) ?? false,
    );
  }

  DirectContractSaveResult withId(int id) => DirectContractSaveResult(
    id: id,
    clientId: clientId,
    invoiceNumber: invoiceNumber,
    replayed: replayed,
  );

  @override
  List<Object?> get props => [id, clientId, invoiceNumber, replayed];
}
