import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';

import '../../../core/helpers/helpers.dart';

/// حالة فاتورة الشراء.
enum PurchaseInvoiceStatus {
  /// مسودة: ملهاش أي أثر على المخزن ولا الخزنة ولا حساب المورد.
  draft('Draft', 'purchase_invoices.status.draft'),

  /// مؤكدة ولسه متدفعش فيها حاجة.
  pending('Pending', 'purchase_invoices.status.pending'),
  partiallyPaid('PartiallyPaid', 'purchase_invoices.status.partially_paid'),
  paid('Paid', 'purchase_invoices.status.paid'),
  cancelled('Cancelled', 'purchase_invoices.status.cancelled'),
  unknown('', 'enums.unknown');

  const PurchaseInvoiceStatus(this.apiValue, this._key);

  final String apiValue;
  final String _key;

  String get label => _key.tr();

  /// الحالات اللي بتظهر في فلتر الليستة.
  static const List<PurchaseInvoiceStatus> selectable = [
    draft,
    pending,
    partiallyPaid,
    paid,
    cancelled,
  ];

  /// مؤكدة ولسه عليها متبقي — ينفع يتدفع عليها.
  bool get isPayable => this == pending || this == partiallyPaid;

  static PurchaseInvoiceStatus fromApi(dynamic value) {
    final raw = value?.toString().trim().toLowerCase() ?? '';
    for (final status in values) {
      if (status.apiValue.isNotEmpty && status.apiValue.toLowerCase() == raw) {
        return status;
      }
    }
    return unknown;
  }
}

/// فاتورة في `GET supplier-purchase-invoices`.
///
/// ⚠️ مفيهاش `supplierId` — كشف المورد بيتفتح من تفاصيل الفاتورة.
class PurchaseInvoiceListItem extends Equatable {
  final int id;
  final String invoiceNumber;
  final String supplierName;
  final String itemsSummary;
  final num quantity;
  final num totalAmount;
  final num paidAmount;
  final num remainingAmount;
  final bool isDirect;
  final DateTime? invoiceDate;
  final PurchaseInvoiceStatus status;
  final int? representativeId;
  final String? representativeName;

  const PurchaseInvoiceListItem({
    required this.id,
    this.invoiceNumber = '',
    this.supplierName = '',
    this.itemsSummary = '',
    this.quantity = 0,
    this.totalAmount = 0,
    this.paidAmount = 0,
    this.remainingAmount = 0,
    this.isDirect = false,
    this.invoiceDate,
    this.status = PurchaseInvoiceStatus.unknown,
    this.representativeId,
    this.representativeName,
  });

  factory PurchaseInvoiceListItem.fromJson(Map<String, dynamic> json) =>
      PurchaseInvoiceListItem(
        id: AppJson.toInt(json['id']) ?? 0,
        invoiceNumber: AppJson.string(json['invoiceNumber']) ?? '',
        supplierName: AppJson.string(json['supplierName']) ?? '',
        itemsSummary: AppJson.string(json['itemsSummary']) ?? '',
        quantity: AppJson.toNum(json['quantity']) ?? 0,
        totalAmount: AppJson.toNum(json['totalAmount']) ?? 0,
        paidAmount: AppJson.toNum(json['paidAmount']) ?? 0,
        remainingAmount: AppJson.toNum(json['remainingAmount']) ?? 0,
        isDirect: AppJson.toBool(json['isDirect']) ?? false,
        invoiceDate: AppFormat.parseDate(json['invoiceDate']),
        status: PurchaseInvoiceStatus.fromApi(json['status']),
        representativeId: AppJson.toInt(json['representativeId']),
        representativeName: AppJson.string(json['representativeName']),
      );

  @override
  List<Object?> get props => [
    id,
    invoiceNumber,
    supplierName,
    itemsSummary,
    quantity,
    totalAmount,
    paidAmount,
    remainingAmount,
    isDirect,
    invoiceDate,
    status,
    representativeId,
    representativeName,
  ];
}

/// سطر في الفاتورة (التفاصيل أو كشف الحساب).
class PurchaseInvoiceLine extends Equatable {
  /// `null` = سطر مباشر (اسم مكتوب بإيد).
  final int? productId;
  final String productName;
  final num quantity;
  final num unitPrice;

  /// مبلغ مش نسبة.
  final num discountAmount;
  final num lineTotal;
  final String? notes;

  const PurchaseInvoiceLine({
    this.productId,
    this.productName = '',
    this.quantity = 0,
    this.unitPrice = 0,
    this.discountAmount = 0,
    this.lineTotal = 0,
    this.notes,
  });

  factory PurchaseInvoiceLine.fromJson(Map<String, dynamic> json) =>
      PurchaseInvoiceLine(
        productId: AppJson.toInt(json['productId']),
        productName: AppJson.string(json['productName']) ?? '',
        quantity: AppJson.toNum(json['quantity']) ?? 0,
        unitPrice: AppJson.toNum(json['unitPrice']) ?? 0,
        discountAmount: AppJson.toNum(json['discountAmount']) ?? 0,
        lineTotal: AppJson.toNum(json['lineTotal']) ?? 0,
        notes: AppJson.string(json['notes']),
      );

  @override
  List<Object?> get props => [
    productId,
    productName,
    quantity,
    unitPrice,
    discountAmount,
    lineTotal,
    notes,
  ];
}

/// تفاصيل فاتورة — نفس الشكل بيرجع بعد الإنشاء والتعديل والتأكيد والدفع.
class PurchaseInvoiceDetails extends Equatable {
  final int id;
  final String invoiceNumber;
  final int supplierId;
  final String supplierName;

  /// `null` في الفاتورة المباشرة (و`warehouseName` = "").
  final int? warehouseId;
  final String warehouseName;
  final bool isDirect;

  /// لو موجود، العقد هو اللي بيتحكم في الفاتورة (التعديل والحذف مقفولين).
  final int? contractId;
  final DateTime? invoiceDate;
  final DateTime? dueDate;
  final num subtotal;
  final num discountAmount;
  final num taxAmount;
  final num totalAmount;
  final num paidAmount;
  final num remainingAmount;
  final int? treasuryId;
  final PurchaseInvoiceStatus status;
  final String? notes;

  /// `null` = الإدارة.
  final int? representativeId;
  final String? representativeName;
  final List<PurchaseInvoiceLine> items;

  const PurchaseInvoiceDetails({
    required this.id,
    this.invoiceNumber = '',
    this.supplierId = 0,
    this.supplierName = '',
    this.warehouseId,
    this.warehouseName = '',
    this.isDirect = false,
    this.contractId,
    this.invoiceDate,
    this.dueDate,
    this.subtotal = 0,
    this.discountAmount = 0,
    this.taxAmount = 0,
    this.totalAmount = 0,
    this.paidAmount = 0,
    this.remainingAmount = 0,
    this.treasuryId,
    this.status = PurchaseInvoiceStatus.unknown,
    this.notes,
    this.representativeId,
    this.representativeName,
    this.items = const [],
  });

  factory PurchaseInvoiceDetails.fromJson(Map<String, dynamic> json) =>
      PurchaseInvoiceDetails(
        id: AppJson.toInt(json['id']) ?? 0,
        invoiceNumber: AppJson.string(json['invoiceNumber']) ?? '',
        supplierId: AppJson.toInt(json['supplierId']) ?? 0,
        supplierName: AppJson.string(json['supplierName']) ?? '',
        warehouseId: AppJson.toInt(json['warehouseId']),
        warehouseName: AppJson.string(json['warehouseName']) ?? '',
        isDirect: AppJson.toBool(json['isDirect']) ?? false,
        contractId: AppJson.toInt(json['contractId']),
        invoiceDate: AppFormat.parseDate(json['invoiceDate']),
        dueDate: AppFormat.parseDate(json['dueDate']),
        subtotal: AppJson.toNum(json['subtotal']) ?? 0,
        discountAmount: AppJson.toNum(json['discountAmount']) ?? 0,
        taxAmount: AppJson.toNum(json['taxAmount']) ?? 0,
        totalAmount: AppJson.toNum(json['totalAmount']) ?? 0,
        paidAmount: AppJson.toNum(json['paidAmount']) ?? 0,
        remainingAmount: AppJson.toNum(json['remainingAmount']) ?? 0,
        treasuryId: AppJson.toInt(json['treasuryId']),
        status: PurchaseInvoiceStatus.fromApi(json['status']),
        notes: AppJson.string(json['notes']),
        representativeId: AppJson.toInt(json['representativeId']),
        representativeName: AppJson.string(json['representativeName']),
        items: AppJson.list(json['items'], PurchaseInvoiceLine.fromJson),
      );

  bool get isDraft => status == PurchaseInvoiceStatus.draft;

  bool get isLinkedToContract => contractId != null;

  /// تاريخ الاستحقاق فات ولسه فيه متبقي.
  bool get isOverdue {
    final due = dueDate;
    if (due == null || remainingAmount <= 0 || isDraft) return false;
    final now = DateTime.now();
    return due.isBefore(DateTime(now.year, now.month, now.day));
  }

  /// نسبة الضريبة — مش بترجع في الرد، فبتتحسب:
  /// `taxAmount ÷ (subtotal − discountAmount) × 100`.
  num get taxRatePercent {
    final base = subtotal - discountAmount;
    if (base <= 0 || taxAmount <= 0) return 0;
    return AppFormat.round2(taxAmount / base * 100);
  }

  /// التعديل والحذف مقفولين للفاتورة المربوطة بعقد أو الملغية.
  bool get isEditable =>
      !isLinkedToContract && status != PurchaseInvoiceStatus.cancelled;

  @override
  List<Object?> get props => [
    id,
    invoiceNumber,
    supplierId,
    supplierName,
    warehouseId,
    warehouseName,
    isDirect,
    contractId,
    invoiceDate,
    dueDate,
    subtotal,
    discountAmount,
    taxAmount,
    totalAmount,
    paidAmount,
    remainingAmount,
    treasuryId,
    status,
    notes,
    representativeId,
    representativeName,
    items,
  ];
}

/// ملخص الفواتير — للأدمن بس (أرقام الشركة كلها).
class PurchaseInvoicesSummary extends Equatable {
  final num totalPurchases;
  final num totalPaid;
  final num totalOutstanding;
  final int invoicesThisMonth;

  const PurchaseInvoicesSummary({
    this.totalPurchases = 0,
    this.totalPaid = 0,
    this.totalOutstanding = 0,
    this.invoicesThisMonth = 0,
  });

  factory PurchaseInvoicesSummary.fromJson(Map<String, dynamic> json) =>
      PurchaseInvoicesSummary(
        totalPurchases: AppJson.toNum(json['totalPurchases']) ?? 0,
        totalPaid: AppJson.toNum(json['totalPaid']) ?? 0,
        totalOutstanding: AppJson.toNum(json['totalOutstanding']) ?? 0,
        invoicesThisMonth: AppJson.toInt(json['invoicesThisMonth']) ?? 0,
      );

  @override
  List<Object?> get props => [
    totalPurchases,
    totalPaid,
    totalOutstanding,
    invoicesThisMonth,
  ];
}

/// فلاتر ليستة الفواتير. [representativeId] = 0 → الإدارة (للأدمن بس).
class PurchaseInvoicesFilter extends Equatable {
  final PurchaseInvoiceStatus? status;
  final int? supplierId;
  final String? supplierName;
  final int? representativeId;

  const PurchaseInvoicesFilter({
    this.status,
    this.supplierId,
    this.supplierName,
    this.representativeId,
  });

  bool get isEmpty =>
      status == null && supplierId == null && representativeId == null;

  Map<String, dynamic> toQuery() => {
    'status': ?status?.apiValue,
    'supplierId': ?supplierId,
    'representativeId': ?representativeId,
  };

  PurchaseInvoicesFilter copyWith({
    PurchaseInvoiceStatus? Function()? status,
    ({int id, String name})? Function()? supplier,
    int? Function()? representativeId,
  }) {
    final pickedSupplier = supplier == null ? null : supplier();
    return PurchaseInvoicesFilter(
      status: status == null ? this.status : status(),
      supplierId: supplier == null ? supplierId : pickedSupplier?.id,
      supplierName: supplier == null ? supplierName : pickedSupplier?.name,
      representativeId: representativeId == null
          ? this.representativeId
          : representativeId(),
    );
  }

  @override
  List<Object?> get props => [
    status,
    supplierId,
    supplierName,
    representativeId,
  ];
}
