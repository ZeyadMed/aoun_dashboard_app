import 'package:equatable/equatable.dart';

import '../../../core/helpers/helpers.dart';
import 'purchase_invoice_model.dart';
import 'supplier_model.dart';

/// رد `GET suppliers/{id}/statement`.
class SupplierStatement extends Equatable {
  final Supplier supplier;
  final SupplierStatementSummary summary;

  /// من الأقدم للأحدث. الملغية مش موجودة، والمسودات بس لو `includeDrafts`.
  final List<StatementInvoice> invoices;

  /// الدفعات المباشرة بس.
  final List<StatementPayment> payments;

  const SupplierStatement({
    required this.supplier,
    this.summary = const SupplierStatementSummary(),
    this.invoices = const [],
    this.payments = const [],
  });

  factory SupplierStatement.fromJson(Map<String, dynamic> json) =>
      SupplierStatement(
        supplier: Supplier.fromJson(AppJson.map(json['supplier']) ?? {}),
        summary: SupplierStatementSummary.fromJson(
          AppJson.map(json['summary']) ?? {},
        ),
        invoices: AppJson.list(json['invoices'], StatementInvoice.fromJson),
        payments: AppJson.list(json['payments'], StatementPayment.fromJson),
      );

  @override
  List<Object?> get props => [supplier, summary, invoices, payments];
}

class SupplierStatementSummary extends Equatable {
  final int invoicesCount;
  final num totalPurchases;

  /// ⚠️ شامل الدفعات المباشرة — متجمعش `payments` عليه.
  final num totalPaid;
  final num totalRemaining;
  final DateTime? firstSupplyDate;
  final DateTime? lastSupplyDate;

  const SupplierStatementSummary({
    this.invoicesCount = 0,
    this.totalPurchases = 0,
    this.totalPaid = 0,
    this.totalRemaining = 0,
    this.firstSupplyDate,
    this.lastSupplyDate,
  });

  factory SupplierStatementSummary.fromJson(Map<String, dynamic> json) =>
      SupplierStatementSummary(
        invoicesCount: AppJson.toInt(json['invoicesCount']) ?? 0,
        totalPurchases: AppJson.toNum(json['totalPurchases']) ?? 0,
        totalPaid: AppJson.toNum(json['totalPaid']) ?? 0,
        totalRemaining: AppJson.toNum(json['totalRemaining']) ?? 0,
        firstSupplyDate: AppFormat.parseDate(json['firstSupplyDate']),
        lastSupplyDate: AppFormat.parseDate(json['lastSupplyDate']),
      );

  @override
  List<Object?> get props => [
    invoicesCount,
    totalPurchases,
    totalPaid,
    totalRemaining,
    firstSupplyDate,
    lastSupplyDate,
  ];
}

/// فاتورة في كشف الحساب.
class StatementInvoice extends Equatable {
  final int id;
  final String invoiceNumber;
  final DateTime? invoiceDate;
  final DateTime? dueDate;
  final String? representativeName;
  final PurchaseInvoiceStatus status;
  final num subtotal;
  final num discountAmount;
  final num taxAmount;
  final num totalAmount;
  final num paidAmount;
  final num remainingAmount;
  final List<PurchaseInvoiceLine> items;

  const StatementInvoice({
    required this.id,
    this.invoiceNumber = '',
    this.invoiceDate,
    this.dueDate,
    this.representativeName,
    this.status = PurchaseInvoiceStatus.unknown,
    this.subtotal = 0,
    this.discountAmount = 0,
    this.taxAmount = 0,
    this.totalAmount = 0,
    this.paidAmount = 0,
    this.remainingAmount = 0,
    this.items = const [],
  });

  factory StatementInvoice.fromJson(Map<String, dynamic> json) =>
      StatementInvoice(
        id: AppJson.toInt(json['id']) ?? 0,
        invoiceNumber: AppJson.string(json['invoiceNumber']) ?? '',
        invoiceDate: AppFormat.parseDate(json['invoiceDate']),
        dueDate: AppFormat.parseDate(json['dueDate']),
        representativeName: AppJson.string(json['representativeName']),
        status: PurchaseInvoiceStatus.fromApi(json['status']),
        subtotal: AppJson.toNum(json['subtotal']) ?? 0,
        discountAmount: AppJson.toNum(json['discountAmount']) ?? 0,
        taxAmount: AppJson.toNum(json['taxAmount']) ?? 0,
        totalAmount: AppJson.toNum(json['totalAmount']) ?? 0,
        paidAmount: AppJson.toNum(json['paidAmount']) ?? 0,
        remainingAmount: AppJson.toNum(json['remainingAmount']) ?? 0,
        items: AppJson.list(json['items'], PurchaseInvoiceLine.fromJson),
      );

  @override
  List<Object?> get props => [
    id,
    invoiceNumber,
    invoiceDate,
    dueDate,
    representativeName,
    status,
    subtotal,
    discountAmount,
    taxAmount,
    totalAmount,
    paidAmount,
    remainingAmount,
    items,
  ];
}

/// دفعة مباشرة للمورد. [id] = `voucherId` (للتعديل والحذف).
class StatementPayment extends Equatable {
  final int id;
  final String voucherNumber;
  final DateTime? date;
  final num amount;
  final String? notes;
  final int? treasuryId;
  final String? treasuryName;
  final String? representativeName;
  final bool canEdit;
  final bool canDelete;

  const StatementPayment({
    required this.id,
    this.voucherNumber = '',
    this.date,
    this.amount = 0,
    this.notes,
    this.treasuryId,
    this.treasuryName,
    this.representativeName,
    this.canEdit = false,
    this.canDelete = false,
  });

  factory StatementPayment.fromJson(Map<String, dynamic> json) =>
      StatementPayment(
        id: AppJson.toInt(json['id']) ?? 0,
        voucherNumber: AppJson.string(json['voucherNumber']) ?? '',
        date: AppFormat.parseDate(json['date']),
        amount: AppJson.toNum(json['amount']) ?? 0,
        notes: AppJson.string(json['notes']),
        treasuryId: AppJson.toInt(json['treasuryId']),
        treasuryName: AppJson.string(json['treasuryName']),
        representativeName: AppJson.string(json['representativeName']),
        canEdit: AppJson.toBool(json['canEdit']) ?? false,
        canDelete: AppJson.toBool(json['canDelete']) ?? false,
      );

  /// رقم السند بيبدأ بـ `PAY-SUP-` وطويل، فبيتعرض آخر 8 حروف بس.
  String get shortVoucherNumber {
    final raw = voucherNumber.replaceFirst(RegExp('^PAY-SUP-'), '');
    if (raw.length <= 8) return raw;
    return '…${raw.substring(raw.length - 8)}';
  }

  @override
  List<Object?> get props => [
    id,
    voucherNumber,
    date,
    amount,
    notes,
    treasuryId,
    treasuryName,
    representativeName,
    canEdit,
    canDelete,
  ];
}

/// فلاتر كشف الحساب.
class SupplierStatementFilter extends Equatable {
  final DateTime? from;
  final DateTime? to;
  final bool includeDrafts;

  /// للأدمن بس: `null` = الكل، `0` = الإدارة، غير كده مندوب.
  final int? representativeId;

  const SupplierStatementFilter({
    this.from,
    this.to,
    this.includeDrafts = false,
    this.representativeId,
  });

  /// [to] بيتبعت آخر اليوم (`T23:59:59`).
  Map<String, dynamic> toQuery() {
    final end = to;
    return {
      if (from != null) 'from': AppFormat.apiDateTime(from!),
      if (end != null)
        'to': AppFormat.apiTimestamp(
          DateTime(end.year, end.month, end.day, 23, 59, 59),
        ),
      'includeDrafts': includeDrafts,
      'representativeId': ?representativeId,
    };
  }

  SupplierStatementFilter copyWith({
    DateTime? Function()? from,
    DateTime? Function()? to,
    bool? includeDrafts,
    int? Function()? representativeId,
  }) => SupplierStatementFilter(
    from: from == null ? this.from : from(),
    to: to == null ? this.to : to(),
    includeDrafts: includeDrafts ?? this.includeDrafts,
    representativeId: representativeId == null
        ? this.representativeId
        : representativeId(),
  );

  @override
  List<Object?> get props => [from, to, includeDrafts, representativeId];
}
