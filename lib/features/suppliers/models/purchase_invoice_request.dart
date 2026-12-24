import 'package:equatable/equatable.dart';

import '../../../core/helpers/helpers.dart';

/// سطر في body الإنشاء أو التعديل.
class PurchaseInvoiceLineRequest extends Equatable {
  /// المخزنية: id المنتج، أو 0 ومعاه [productName] لصنف جديد (لو فيه منتج
  /// بنفس الاسم بالظبط بيتربط بيه، وإلا بيتضاف للكتالوج). المباشرة: `null`.
  final int? productId;
  final String? productName;
  final num quantity;
  final num unitPrice;
  final num discountAmount;
  final String? notes;

  const PurchaseInvoiceLineRequest({
    this.productId,
    this.productName,
    required this.quantity,
    required this.unitPrice,
    this.discountAmount = 0,
    this.notes,
  });

  /// `quantity × unitPrice` قبل الخصم.
  num get gross => quantity * unitPrice;

  /// `quantity × unitPrice − discountAmount`.
  num get lineTotal => gross - discountAmount;

  Map<String, dynamic> toJson({required bool direct}) => {
    if (!direct) 'productId': productId ?? 0,
    'productName': (direct || productId == 0) ? productName?.trim() : null,
    'quantity': quantity,
    'unitPrice': unitPrice,
    'discountAmount': discountAmount,
    'notes': _clean(notes),
  };

  @override
  List<Object?> get props => [
    productId,
    productName,
    quantity,
    unitPrice,
    discountAmount,
    notes,
  ];
}

/// الإجماليات اللي بتتعرض لايف في الفورم — نفس حسبة السيرفر.
class PurchaseInvoiceTotals extends Equatable {
  /// `Σ(quantity × unitPrice)`.
  final num subtotal;

  /// `Σ` خصومات الأسطر.
  final num discountAmount;

  /// `(subtotal − discountAmount) × taxRatePercent ÷ 100`.
  final num taxAmount;

  const PurchaseInvoiceTotals({
    this.subtotal = 0,
    this.discountAmount = 0,
    this.taxAmount = 0,
  });

  factory PurchaseInvoiceTotals.of(
    Iterable<PurchaseInvoiceLineRequest> lines,
    num taxRatePercent,
  ) {
    num subtotal = 0;
    num discount = 0;
    for (final line in lines) {
      subtotal += line.gross;
      discount += line.discountAmount;
    }
    final tax = (subtotal - discount) * taxRatePercent / 100;
    return PurchaseInvoiceTotals(
      subtotal: AppFormat.round2(subtotal),
      discountAmount: AppFormat.round2(discount),
      taxAmount: AppFormat.round2(tax),
    );
  }

  /// `subtotal − discountAmount + taxAmount`.
  num get totalAmount => AppFormat.round2(subtotal - discountAmount + taxAmount);

  @override
  List<Object?> get props => [subtotal, discountAmount, taxAmount];
}

/// Body إنشاء فاتورة أو تعديلها (مخزنية أو مباشرة).
///
/// في التعديل لازم كل الحقول تتبعت، و[paidAmount] = إجمالي المدفوع الجديد
/// (مش زيادة على القديم).
class PurchaseInvoiceRequest extends Equatable {
  final bool isDirect;
  final int supplierId;

  /// المخزنية بس.
  final int? warehouseId;
  final DateTime invoiceDate;
  final DateTime? dueDate;
  final num taxRatePercent;
  final num paidAmount;

  /// مطلوبة لو [paidAmount] > 0 والفاتورة مش مسودة.
  final int? treasuryId;

  /// المخزنية بس — المباشرة مؤكدة دايماً.
  final bool isDraft;

  /// المخزنية بس. `false` = الكمية مش بتدخل المخزن.
  final bool autoPostInventory;
  final String? notes;

  /// للأدمن بس: رقم مندوب، أو 0 للإدارة. في التعديل `null` = سيبه زي ما
  /// هو. المندوب بيتبعت `null` (السيرفر بيتجاهله أصلاً).
  final int? representativeId;
  final List<PurchaseInvoiceLineRequest> items;

  const PurchaseInvoiceRequest({
    required this.isDirect,
    required this.supplierId,
    required this.invoiceDate,
    required this.items,
    this.warehouseId,
    this.dueDate,
    this.taxRatePercent = 0,
    this.paidAmount = 0,
    this.treasuryId,
    this.isDraft = false,
    this.autoPostInventory = true,
    this.notes,
    this.representativeId,
  });

  PurchaseInvoiceTotals get totals =>
      PurchaseInvoiceTotals.of(items, taxRatePercent);

  /// الخزنة بتتبعت بس لو فيه مدفوع.
  Map<String, dynamic> toJson() => {
    'supplierId': supplierId,
    if (!isDirect) 'warehouseId': warehouseId,
    'invoiceDate': AppFormat.apiDateTime(invoiceDate),
    'dueDate': dueDate == null ? null : AppFormat.apiDateTime(dueDate!),
    'taxRatePercent': taxRatePercent,
    'paidAmount': paidAmount,
    'treasuryId': paidAmount > 0 ? treasuryId : null,
    if (!isDirect) 'isDraft': isDraft,
    if (!isDirect) 'autoPostInventory': autoPostInventory,
    'notes': _clean(notes),
    'representativeId': representativeId,
    'items': [for (final item in items) item.toJson(direct: isDirect)],
  };

  PurchaseInvoiceRequest copyWith({bool? isDraft}) => PurchaseInvoiceRequest(
    isDirect: isDirect,
    supplierId: supplierId,
    warehouseId: warehouseId,
    invoiceDate: invoiceDate,
    dueDate: dueDate,
    taxRatePercent: taxRatePercent,
    paidAmount: paidAmount,
    treasuryId: treasuryId,
    isDraft: isDraft ?? this.isDraft,
    autoPostInventory: autoPostInventory,
    notes: notes,
    representativeId: representativeId,
    items: items,
  );

  @override
  List<Object?> get props => [
    isDirect,
    supplierId,
    warehouseId,
    invoiceDate,
    dueDate,
    taxRatePercent,
    paidAmount,
    treasuryId,
    isDraft,
    autoPostInventory,
    notes,
    representativeId,
    items,
  ];
}

/// Body أي دفعة: على فاتورة، أو مباشرة للمورد (إضافة وتعديل).
///
/// ⚠️ في تعديل الدفعة المباشرة الملاحظة الحالية لازم تتبعت (`null` بيمسحها).
class SupplierPaymentRequest extends Equatable {
  final int treasuryId;
  final num amount;

  /// `DateOnly` بصيغة `yyyy-MM-dd`.
  final DateTime? paymentDate;
  final String? notes;

  const SupplierPaymentRequest({
    required this.treasuryId,
    required this.amount,
    this.paymentDate,
    this.notes,
  });

  Map<String, dynamic> toJson() => {
    'treasuryId': treasuryId,
    'amount': amount,
    'paymentDate': paymentDate == null
        ? null
        : AppFormat.apiDate(paymentDate!),
    'notes': _clean(notes),
  };

  @override
  List<Object?> get props => [treasuryId, amount, paymentDate, notes];
}

/// رد الدفعة المباشرة (إضافة وتعديل) — للإيصال "المستحق قبل ← بعد".
class SupplierPaymentResult extends Equatable {
  final int voucherId;
  final String voucherNumber;
  final String supplierName;
  final num amount;
  final DateTime? date;
  final String? treasuryName;
  final num? treasuryBalanceAfter;
  final num supplierOwedBefore;
  final num supplierOwedAfter;

  const SupplierPaymentResult({
    required this.voucherId,
    this.voucherNumber = '',
    this.supplierName = '',
    this.amount = 0,
    this.date,
    this.treasuryName,
    this.treasuryBalanceAfter,
    this.supplierOwedBefore = 0,
    this.supplierOwedAfter = 0,
  });

  factory SupplierPaymentResult.fromJson(Map<String, dynamic> json) =>
      SupplierPaymentResult(
        voucherId: AppJson.toInt(json['voucherId']) ?? 0,
        voucherNumber: AppJson.string(json['voucherNumber']) ?? '',
        supplierName: AppJson.string(json['supplierName']) ?? '',
        amount: AppJson.toNum(json['amount']) ?? 0,
        date: AppFormat.parseDate(json['date']),
        treasuryName: AppJson.string(json['treasuryName']),
        treasuryBalanceAfter: AppJson.toNum(json['treasuryBalanceAfter']),
        supplierOwedBefore: AppJson.toNum(json['supplierOwedBefore']) ?? 0,
        supplierOwedAfter: AppJson.toNum(json['supplierOwedAfter']) ?? 0,
      );

  @override
  List<Object?> get props => [
    voucherId,
    voucherNumber,
    supplierName,
    amount,
    date,
    treasuryName,
    treasuryBalanceAfter,
    supplierOwedBefore,
    supplierOwedAfter,
  ];
}

String? _clean(String? text) {
  final trimmed = text?.trim();
  return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
}
