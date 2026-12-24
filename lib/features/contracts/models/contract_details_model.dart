import 'package:equatable/equatable.dart';

import '../../../core/enum/app_enums.dart';
import '../../../core/helpers/helpers.dart';

/// ─────────────────────────────────────────────────────────────
/// `GET /contracts/{contractId}/details`
///
/// بيستخدمه: شاشة التفاصيل، فورم التعديل (بيتملي منه)، والمشاركة.
/// ─────────────────────────────────────────────────────────────
class ContractDetails extends Equatable {
  final ContractInfo contract;
  final List<ContractLineItem> items;
  final ContractParty client;

  /// `null` = عقد الإدارة (ملهوش مندوب).
  final ContractParty? representative;

  /// للعقد المباشر المربوط بمورد.
  final ContractSupplier? supplier;

  /// فاتورة الشراء المربوطة بالعقد المباشر.
  final ContractSupplierInvoice? supplierInvoice;
  final ContractDetailsSummary summary;

  /// أقرب قسط لسه مدفوعش بالكامل — `null` لو العقد اتسدد.
  final NextInstallment? nextInstallment;
  final List<ContractInstallment> installments;
  final List<ContractPayment> payments;

  const ContractDetails({
    required this.contract,
    required this.client,
    this.items = const [],
    this.representative,
    this.supplier,
    this.supplierInvoice,
    this.summary = const ContractDetailsSummary(),
    this.nextInstallment,
    this.installments = const [],
    this.payments = const [],
  });

  factory ContractDetails.fromJson(Map<String, dynamic> json) {
    final representative = AppJson.map(json['representative']);
    final supplier = AppJson.map(json['supplier']);
    final invoice = AppJson.map(json['supplierInvoice']);
    final next = AppJson.map(json['nextInstallment']);

    return ContractDetails(
      contract: ContractInfo.fromJson(AppJson.map(json['contract']) ?? const {}),
      items: AppJson.list(json['items'], ContractLineItem.fromJson),
      client: ContractParty.fromJson(AppJson.map(json['client']) ?? const {}),
      representative:
          representative == null ? null : ContractParty.fromJson(representative),
      supplier: supplier == null ? null : ContractSupplier.fromJson(supplier),
      supplierInvoice:
          invoice == null ? null : ContractSupplierInvoice.fromJson(invoice),
      summary: ContractDetailsSummary.fromJson(
        AppJson.map(json['summary']) ?? const {},
      ),
      nextInstallment: next == null ? null : NextInstallment.fromJson(next),
      installments:
          AppJson.list(json['installments'], ContractInstallment.fromJson),
      payments: AppJson.list(json['payments'], ContractPayment.fromJson),
    );
  }

  int get id => contract.id;

  bool get isManagement => representative == null || representative!.id == 0;

  /// أسماء المنتجات مفصولة بـ "، "، و`null` لو مفيش.
  String? get productNames {
    final names = items
        .map((e) => e.productName.trim())
        .where((name) => name.isNotEmpty)
        .toList();
    return names.isEmpty ? null : names.join('، ');
  }

  /// فيه أي دفعة تحصيل أقساط؟ (المقدم مش بيتحسب)
  bool get hasInstallmentPayments =>
      payments.any((p) => p.kind == ContractPaymentKind.installment);

  /// إجمالي تكلفة الأصناف (سعر الشراء × الكمية).
  num get totalCost =>
      items.fold<num>(0, (sum, e) => sum + e.purchasePrice * e.quantity);

  // ─── قواعد الأكشنز (من غير الصلاحيات) ─────────────────────────

  /// التعديل: مش ملغي، ومفيش تحصيل أقساط، ومش مكتمل — إلا عقد كاش
  /// مدفوع كله (ده بيبقى مكتمل من أول يوم وينفع يتعدّل).
  bool get isEditable {
    final status = contract.status;
    if (status == ContractStatus.cancelled || hasInstallmentPayments) {
      return false;
    }
    return status != ContractStatus.completed || contract.paymentType.isCash;
  }

  /// الإلغاء: مش ملغي قبل كده، ومفيش أي قسط اتحصّل.
  bool get isCancellable =>
      contract.status != ContractStatus.cancelled && !hasInstallmentPayments;

  /// الحذف: لازم يكون ملغي الأول.
  bool get isDeletable => contract.status == ContractStatus.cancelled;

  /// التحصيل: العقد نشط وعليه باقي. المكتمل والملغي السيرفر بيرفضهم.
  bool get canCollect =>
      contract.status == ContractStatus.active && summary.totalRemaining > 0;

  /// دفعة برقم السند (`payments[].id`)، و`null` لو مش موجودة.
  ContractPayment? paymentById(int id) {
    for (final payment in payments) {
      if (payment.id == id) return payment;
    }
    return null;
  }

  ContractDetails copyWith({ContractInfo? contract}) => ContractDetails(
        contract: contract ?? this.contract,
        items: items,
        client: client,
        representative: representative,
        supplier: supplier,
        supplierInvoice: supplierInvoice,
        summary: summary,
        nextInstallment: nextInstallment,
        installments: installments,
        payments: payments,
      );

  @override
  List<Object?> get props => [
        contract,
        items,
        client,
        representative,
        supplier,
        supplierInvoice,
        summary,
        nextInstallment,
        installments,
        payments,
      ];
}

/// بيانات العقد نفسه.
class ContractInfo extends Equatable {
  final int id;
  final bool isDirectContract;

  /// الخزنة اللي استلمت المقدم — `null` لو مفيش مقدم.
  final int? treasuryId;
  final DateTime? dateOfSale;

  /// سعر البيع الكاش، قبل إضافة نسبة الفائدة.
  final num cashPrice;
  final num downPayment;

  /// نسبة الزيادة على الباقي بعد المقدم (%) — 0 في الكاش.
  final num profitRate;
  final int installmentsCount;
  final num installmentAmount;
  final PaymentFrequency paymentFrequency;
  final PaymentType paymentType;
  final DateTime? firstInstallmentDate;
  final ContractStatus status;
  final String? notes;
  final DateTime? createdAt;

  /// عمولة المندوب ونسبتها — **للأدمن بس**. ممكن تبقى سالبة لو العقد
  /// اتباع بخسارة.
  final num? representativeCommission;
  final num? representativeCommissionPercent;
  final int? supplierId;

  /// `null` لو السيرفر مرجّعهوش (النسخ القديمة).
  final bool? isCustomInstallmentAmount;

  const ContractInfo({
    required this.id,
    this.isDirectContract = false,
    this.treasuryId,
    this.dateOfSale,
    this.cashPrice = 0,
    this.downPayment = 0,
    this.profitRate = 0,
    this.installmentsCount = 0,
    this.installmentAmount = 0,
    this.paymentFrequency = PaymentFrequency.unknown,
    this.paymentType = PaymentType.unknown,
    this.firstInstallmentDate,
    this.status = ContractStatus.unknown,
    this.notes,
    this.createdAt,
    this.representativeCommission,
    this.representativeCommissionPercent,
    this.supplierId,
    this.isCustomInstallmentAmount,
  });

  // `profitShareRate` داخلي ومش بيتعرض — مش بنقراه أصلاً.
  factory ContractInfo.fromJson(Map<String, dynamic> json) => ContractInfo(
        id: AppJson.toInt(json['id']) ?? 0,
        isDirectContract: AppJson.toBool(json['isDirectContract']) ?? false,
        treasuryId: AppJson.toInt(json['treasuryId']),
        dateOfSale: AppFormat.parseDate(json['dateOfSale']),
        cashPrice: AppJson.toNum(json['cashPrice']) ?? 0,
        downPayment: AppJson.toNum(json['downPayment']) ?? 0,
        profitRate: AppJson.toNum(json['profitRate']) ?? 0,
        installmentsCount: AppJson.toInt(json['installmentsCount']) ?? 0,
        installmentAmount: AppJson.toNum(json['installmentAmount']) ?? 0,
        paymentFrequency: PaymentFrequency.fromApi(json['paymentFrequency']),
        paymentType: PaymentType.fromApi(json['paymentType']),
        firstInstallmentDate:
            AppFormat.parseDate(json['firstInstallmentDate']),
        status: ContractStatus.fromApi(json['status']),
        notes: AppJson.string(json['notes']),
        createdAt: AppFormat.parseDate(json['createdAt']),
        representativeCommission:
            AppJson.toNum(json['representativeCommission']),
        representativeCommissionPercent:
            AppJson.toNum(json['representativeCommissionPercent']),
        supplierId: AppJson.toInt(json['supplierId']),
        isCustomInstallmentAmount:
            AppJson.toBool(json['isCustomInstallmentAmount']),
      );

  ContractInfo copyWith({ContractStatus? status}) => ContractInfo(
        id: id,
        isDirectContract: isDirectContract,
        treasuryId: treasuryId,
        dateOfSale: dateOfSale,
        cashPrice: cashPrice,
        downPayment: downPayment,
        profitRate: profitRate,
        installmentsCount: installmentsCount,
        installmentAmount: installmentAmount,
        paymentFrequency: paymentFrequency,
        paymentType: paymentType,
        firstInstallmentDate: firstInstallmentDate,
        status: status ?? this.status,
        notes: notes,
        createdAt: createdAt,
        representativeCommission: representativeCommission,
        representativeCommissionPercent: representativeCommissionPercent,
        supplierId: supplierId,
        isCustomInstallmentAmount: isCustomInstallmentAmount,
      );

  @override
  List<Object?> get props => [
        id,
        isDirectContract,
        treasuryId,
        dateOfSale,
        cashPrice,
        downPayment,
        profitRate,
        installmentsCount,
        installmentAmount,
        paymentFrequency,
        paymentType,
        firstInstallmentDate,
        status,
        notes,
        createdAt,
        representativeCommission,
        representativeCommissionPercent,
        supplierId,
        isCustomInstallmentAmount,
      ];
}

/// صنف في العقد. في العقد المباشر مفيش منتج ولا مخزن.
class ContractLineItem extends Equatable {
  final int id;
  final int? productId;
  final String productName;
  final int? warehouseId;
  final String? warehouseName;
  final num quantity;

  /// سعر شراء الوحدة — **للأدمن بس**.
  final num purchasePrice;

  const ContractLineItem({
    required this.id,
    this.productId,
    this.productName = '',
    this.warehouseId,
    this.warehouseName,
    this.quantity = 1,
    this.purchasePrice = 0,
  });

  factory ContractLineItem.fromJson(Map<String, dynamic> json) =>
      ContractLineItem(
        id: AppJson.toInt(json['id']) ?? 0,
        productId: AppJson.toInt(json['productId']),
        productName: AppJson.string(json['productName']) ?? '',
        warehouseId: AppJson.toInt(json['warehouseId']),
        warehouseName: AppJson.string(json['warehouseName']),
        quantity: AppJson.toNum(json['quantity']) ?? 1,
        purchasePrice: AppJson.toNum(json['purchasePrice']) ?? 0,
      );

  @override
  List<Object?> get props => [
        id,
        productId,
        productName,
        warehouseId,
        warehouseName,
        quantity,
        purchasePrice,
      ];
}

/// العميل أو المندوب.
class ContractParty extends Equatable {
  final int id;
  final String fullName;
  final String phoneNumber;
  final String? address;

  const ContractParty({
    required this.id,
    this.fullName = '',
    this.phoneNumber = '',
    this.address,
  });

  factory ContractParty.fromJson(Map<String, dynamic> json) => ContractParty(
        id: AppJson.toInt(json['id']) ?? 0,
        fullName: AppJson.string(json['fullName']) ?? '',
        phoneNumber: AppJson.string(json['phoneNumber']) ?? '',
        address: AppJson.string(json['address']),
      );

  @override
  List<Object?> get props => [id, fullName, phoneNumber, address];
}

/// المورد المربوط بالعقد المباشر.
class ContractSupplier extends Equatable {
  final int id;
  final String fullName;
  final String phoneNumber;

  /// تكلفة البضاعة (للمعلومة بس).
  final num amountOwed;

  const ContractSupplier({
    required this.id,
    this.fullName = '',
    this.phoneNumber = '',
    this.amountOwed = 0,
  });

  factory ContractSupplier.fromJson(Map<String, dynamic> json) =>
      ContractSupplier(
        id: AppJson.toInt(json['id']) ?? 0,
        fullName: AppJson.string(json['fullName']) ?? '',
        phoneNumber: AppJson.string(json['phoneNumber']) ?? '',
        amountOwed: AppJson.toNum(json['amountOwed']) ?? 0,
      );

  @override
  List<Object?> get props => [id, fullName, phoneNumber, amountOwed];
}

/// فاتورة الشراء المربوطة بالعقد المباشر.
class ContractSupplierInvoice extends Equatable {
  final int id;
  final String invoiceNumber;
  final int? supplierId;
  final num paidAmount;
  final int? treasuryId;
  final num totalAmount;

  const ContractSupplierInvoice({
    required this.id,
    this.invoiceNumber = '',
    this.supplierId,
    this.paidAmount = 0,
    this.treasuryId,
    this.totalAmount = 0,
  });

  factory ContractSupplierInvoice.fromJson(Map<String, dynamic> json) =>
      ContractSupplierInvoice(
        id: AppJson.toInt(json['id']) ?? 0,
        invoiceNumber: AppJson.string(json['invoiceNumber']) ?? '',
        supplierId: AppJson.toInt(json['supplierId']),
        paidAmount: AppJson.toNum(json['paidAmount']) ?? 0,
        treasuryId: AppJson.toInt(json['treasuryId']),
        totalAmount: AppJson.toNum(json['totalAmount']) ?? 0,
      );

  @override
  List<Object?> get props =>
      [id, invoiceNumber, supplierId, paidAmount, treasuryId, totalAmount];
}

/// ملخص السداد.
class ContractDetailsSummary extends Equatable {
  final num totalContractAmount;
  final num totalPaid;
  final num totalRemaining;

  /// المبلغ المتأخر في العقد ده.
  final num overdueAmount;
  final int paidInstallmentsCount;
  final int totalInstallmentsCount;

  /// من 0 لـ 100.
  final num progressPercent;

  const ContractDetailsSummary({
    this.totalContractAmount = 0,
    this.totalPaid = 0,
    this.totalRemaining = 0,
    this.overdueAmount = 0,
    this.paidInstallmentsCount = 0,
    this.totalInstallmentsCount = 0,
    this.progressPercent = 0,
  });

  factory ContractDetailsSummary.fromJson(Map<String, dynamic> json) =>
      ContractDetailsSummary(
        totalContractAmount: AppJson.toNum(json['totalContractAmount']) ?? 0,
        totalPaid: AppJson.toNum(json['totalPaid']) ?? 0,
        totalRemaining: AppJson.toNum(json['totalRemaining']) ?? 0,
        overdueAmount: AppJson.toNum(json['overdueAmount']) ?? 0,
        paidInstallmentsCount: AppJson.toInt(json['paidInstallmentsCount']) ?? 0,
        totalInstallmentsCount:
            AppJson.toInt(json['totalInstallmentsCount']) ?? 0,
        progressPercent: AppJson.toNum(json['progressPercent']) ?? 0,
      );

  /// نسبة التقدّم من 0 لـ 1 (للـ progress indicators).
  double get progress => (progressPercent / 100).clamp(0.0, 1.0).toDouble();

  @override
  List<Object?> get props => [
        totalContractAmount,
        totalPaid,
        totalRemaining,
        overdueAmount,
        paidInstallmentsCount,
        totalInstallmentsCount,
        progressPercent,
      ];
}

/// أقرب قسط لسه مدفوعش بالكامل.
class NextInstallment extends Equatable {
  final int sequence;

  /// الباقي من القسط ده.
  final num amount;
  final DateTime? dueDate;

  const NextInstallment({
    required this.sequence,
    this.amount = 0,
    this.dueDate,
  });

  factory NextInstallment.fromJson(Map<String, dynamic> json) =>
      NextInstallment(
        sequence: AppJson.toInt(json['sequence']) ?? 0,
        amount: AppJson.toNum(json['amount']) ?? 0,
        dueDate: AppFormat.parseDate(json['dueDate']),
      );

  @override
  List<Object?> get props => [sequence, amount, dueDate];
}

/// قسط في جدول الأقساط.
class ContractInstallment extends Equatable {
  final int id;
  final int sequence;
  final DateTime? dueDate;
  final num dueAmount;
  final num paidAmount;
  final num remaining;
  final DateTime? paidDate;
  final InstallmentStatus status;
  final bool isOverdue;

  /// الدفعات اللي غطّت القسط ده.
  final List<InstallmentPart> parts;

  const ContractInstallment({
    required this.id,
    required this.sequence,
    this.dueDate,
    this.dueAmount = 0,
    this.paidAmount = 0,
    this.remaining = 0,
    this.paidDate,
    this.status = InstallmentStatus.unknown,
    this.isOverdue = false,
    this.parts = const [],
  });

  factory ContractInstallment.fromJson(Map<String, dynamic> json) =>
      ContractInstallment(
        id: AppJson.toInt(json['id']) ?? 0,
        sequence: AppJson.toInt(json['sequence']) ?? 0,
        dueDate: AppFormat.parseDate(json['dueDate']),
        dueAmount: AppJson.toNum(json['dueAmount']) ?? 0,
        paidAmount: AppJson.toNum(json['paidAmount']) ?? 0,
        remaining: AppJson.toNum(json['remaining']) ?? 0,
        paidDate: AppFormat.parseDate(json['paidDate']),
        status: InstallmentStatus.fromApi(json['status']),
        isOverdue: AppJson.toBool(json['isOverdue']) ?? false,
        parts: AppJson.list(json['parts'], InstallmentPart.fromJson),
      );

  @override
  List<Object?> get props => [
        id,
        sequence,
        dueDate,
        dueAmount,
        paidAmount,
        remaining,
        paidDate,
        status,
        isOverdue,
        parts,
      ];
}

/// جزء من دفعة راح لقسط معيّن.
class InstallmentPart extends Equatable {
  final int voucherId;
  final String voucherNumber;
  final DateTime? date;

  /// الجزء اللي راح للقسط ده.
  final num amount;

  /// إجمالي الدفعة كلها (ممكن تكون غطّت كذا قسط).
  final num voucherTotal;
  final int? treasuryId;
  final String? treasuryName;
  final String? notes;

  const InstallmentPart({
    required this.voucherId,
    this.voucherNumber = '',
    this.date,
    this.amount = 0,
    this.voucherTotal = 0,
    this.treasuryId,
    this.treasuryName,
    this.notes,
  });

  factory InstallmentPart.fromJson(Map<String, dynamic> json) =>
      InstallmentPart(
        voucherId: AppJson.toInt(json['voucherId']) ?? 0,
        voucherNumber: AppJson.string(json['voucherNumber']) ?? '',
        date: AppFormat.parseDate(json['date']),
        amount: AppJson.toNum(json['amount']) ?? 0,
        voucherTotal: AppJson.toNum(json['voucherTotal']) ?? 0,
        treasuryId: AppJson.toInt(json['treasuryId']),
        treasuryName: AppJson.string(json['treasuryName']),
        notes: AppJson.string(json['notes']),
      );

  @override
  List<Object?> get props => [
        voucherId,
        voucherNumber,
        date,
        amount,
        voucherTotal,
        treasuryId,
        treasuryName,
        notes,
      ];
}

/// سند قبض في العقد (مقدم أو تحصيل).
class ContractPayment extends Equatable {
  final int id;
  final String voucherNumber;
  final DateTime? date;
  final num amount;
  final int? treasuryId;
  final String? treasuryName;
  final ContractPaymentKind kind;
  final String? notes;

  /// الأقساط اللي الدفعة دي غطّتها.
  final List<PaymentCoverage> installments;

  /// ينفع تتعدّل أو تتحذف (Prompt 3).
  final bool canEdit;
  final bool canDelete;

  const ContractPayment({
    required this.id,
    this.voucherNumber = '',
    this.date,
    this.amount = 0,
    this.treasuryId,
    this.treasuryName,
    this.kind = ContractPaymentKind.unknown,
    this.notes,
    this.installments = const [],
    this.canEdit = false,
    this.canDelete = false,
  });

  factory ContractPayment.fromJson(Map<String, dynamic> json) =>
      ContractPayment(
        id: AppJson.toInt(json['id']) ?? 0,
        voucherNumber: AppJson.string(json['voucherNumber']) ?? '',
        date: AppFormat.parseDate(json['date']),
        amount: AppJson.toNum(json['amount']) ?? 0,
        treasuryId: AppJson.toInt(json['treasuryId']),
        treasuryName: AppJson.string(json['treasuryName']),
        kind: ContractPaymentKind.fromApi(json['kind']),
        notes: AppJson.string(json['notes']),
        installments:
            AppJson.list(json['installments'], PaymentCoverage.fromJson),
        canEdit: AppJson.toBool(json['canEdit']) ?? false,
        canDelete: AppJson.toBool(json['canDelete']) ?? false,
      );

  @override
  List<Object?> get props => [
        id,
        voucherNumber,
        date,
        amount,
        treasuryId,
        treasuryName,
        kind,
        notes,
        installments,
        canEdit,
        canDelete,
      ];
}

/// قسط غطّته دفعة.
class PaymentCoverage extends Equatable {
  final int installmentId;
  final int sequence;
  final num amount;

  const PaymentCoverage({
    required this.installmentId,
    required this.sequence,
    this.amount = 0,
  });

  factory PaymentCoverage.fromJson(Map<String, dynamic> json) =>
      PaymentCoverage(
        installmentId: AppJson.toInt(json['installmentId']) ?? 0,
        sequence: AppJson.toInt(json['sequence']) ?? 0,
        amount: AppJson.toNum(json['amount']) ?? 0,
      );

  @override
  List<Object?> get props => [installmentId, sequence, amount];
}
