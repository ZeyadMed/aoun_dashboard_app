import 'package:flutter/material.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../models/purchase_invoice_model.dart';
import '../../../../../models/purchase_invoice_request.dart';

/// صنف واحد في الفورم.
///
/// المخزنية: [productId] = id منتج من الكتالوج، أو 0 ومعاه [newProductName]
/// (صنف جديد). المباشرة: الاسم نص حر في [productName].
class PurchaseInvoiceItemDraft {
  PurchaseInvoiceItemDraft({
    this.productId,
    this.newProductName,
    String productName = '',
    num? quantity,
    num? unitPrice,
    num? discountAmount,
    this.notes,
  }) : productName = TextEditingController(text: productName),
       quantity = TextEditingController(text: AppFormat.editable(quantity)),
       unitPrice = TextEditingController(text: AppFormat.editable(unitPrice)),
       discount = TextEditingController(text: AppFormat.editable(discountAmount));

  factory PurchaseInvoiceItemDraft.fromLine(
    PurchaseInvoiceLine line, {
    required bool direct,
  }) => PurchaseInvoiceItemDraft(
    productId: direct ? null : line.productId,
    productName: line.productName,
    quantity: line.quantity,
    unitPrice: line.unitPrice,
    discountAmount: line.discountAmount > 0 ? line.discountAmount : null,
    notes: line.notes,
  );

  int? productId;
  String? newProductName;

  /// للفاتورة المباشرة، وكاسم احتياطي للمخزنية في التعديل.
  final TextEditingController productName;
  final TextEditingController quantity;
  final TextEditingController unitPrice;
  final TextEditingController discount;

  /// ملاحظة السطر — مش بتتعدّل من هنا، بس بتتبعت زي ما هي في التعديل.
  final String? notes;

  num get _quantity => AppFormat.parseNumber(quantity.text) ?? 0;
  num get _unitPrice => AppFormat.parseNumber(unitPrice.text) ?? 0;
  num get _discount => AppFormat.parseNumber(discount.text) ?? 0;

  /// `quantity × unitPrice` قبل الخصم.
  num get gross => AppFormat.round2(_quantity * _unitPrice);

  PurchaseInvoiceLineRequest toLine({required bool direct}) =>
      PurchaseInvoiceLineRequest(
        productId: direct ? null : productId,
        productName: direct ? productName.text : newProductName,
        quantity: _quantity,
        unitPrice: _unitPrice,
        discountAmount: _discount,
        notes: notes,
      );

  void addListener(VoidCallback listener) {
    for (final c in [productName, quantity, unitPrice, discount]) {
      c.addListener(listener);
    }
  }

  void dispose() {
    productName.dispose();
    quantity.dispose();
    unitPrice.dispose();
    discount.dispose();
  }
}

/// حالة فورم فاتورة الشراء. [ChangeNotifier] عشان الإجماليات تتحسب لايف
/// مع أي تغيير.
class PurchaseInvoiceFormController extends ChangeNotifier {
  PurchaseInvoiceFormController({
    required this.isDirect,
    required this.isAdmin,
    this.initial,
    int? supplierId,
    String? supplierName,
    int? productId,
  }) : supplierId = initial?.supplierId ?? supplierId,
       supplierName = initial?.supplierName ?? supplierName,
       warehouseId = initial?.warehouseId,
       warehouseName = initial?.warehouseName,
       invoiceDate = initial?.invoiceDate ?? DateTime.now(),
       dueDate = initial?.dueDate,
       treasuryId = initial?.treasuryId,
       // صاحب الفاتورة للأدمن: `null` في الرد = الإدارة (0).
       representativeId = isAdmin ? (initial?.representativeId ?? 0) : null,
       taxRate = TextEditingController(
         text: AppFormat.editable(
           (initial?.taxRatePercent ?? 0) > 0 ? initial!.taxRatePercent : null,
         ),
       ),
       paid = TextEditingController(
         text: AppFormat.editable(
           (initial?.paidAmount ?? 0) > 0 ? initial!.paidAmount : null,
         ),
       ),
       notes = TextEditingController(text: initial?.notes ?? '') {
    final lines = initial?.items ?? const <PurchaseInvoiceLine>[];
    if (lines.isEmpty) {
      // [productId] من "طلب شراء" في تنبيهات المخزون.
      _items.add(PurchaseInvoiceItemDraft(productId: productId));
    } else {
      for (final line in lines) {
        _items.add(PurchaseInvoiceItemDraft.fromLine(line, direct: isDirect));
      }
    }
    for (final item in _items) {
      item.addListener(notifyListeners);
    }
    taxRate.addListener(notifyListeners);
    paid.addListener(notifyListeners);
  }

  final bool isDirect;
  final bool isAdmin;

  /// الفاتورة اللي بتتعدّل، و`null` في الإنشاء.
  final PurchaseInvoiceDetails? initial;

  bool get isEdit => initial != null;

  int? supplierId;

  /// الاسم لحد ما قايمة الموردين تتحمّل (أو مورد لسه متضاف).
  String? supplierName;
  int? warehouseId;
  String? warehouseName;
  DateTime invoiceDate;
  DateTime? dueDate;
  int? treasuryId;
  int? representativeId;
  bool autoPostInventory = true;

  /// الزرار اللي اتداس عليه "حفظ كمسودة" — الخزنة مش مطلوبة للمسودة،
  /// فالـ validator بيقراه وقت التحقق.
  bool submittingDraft = false;

  final TextEditingController taxRate;
  final TextEditingController paid;
  final TextEditingController notes;

  final List<PurchaseInvoiceItemDraft> _items = [];

  List<PurchaseInvoiceItemDraft> get items => List.unmodifiable(_items);

  num get taxRatePercent => AppFormat.parseNumber(taxRate.text) ?? 0;

  num get paidAmount => AppFormat.parseNumber(paid.text) ?? 0;

  List<PurchaseInvoiceLineRequest> get lines => [
    for (final item in _items) item.toLine(direct: isDirect),
  ];

  PurchaseInvoiceTotals get totals =>
      PurchaseInvoiceTotals.of(lines, taxRatePercent);

  /// المسدد بدفعات مباشرة مش معروف هنا — السيرفر بيتأكد منه. اللي نعرفه إن
  /// المدفوع الحالي مينفعش يتجاوز الإجمالي.
  bool get paidExceedsTotal => paidAmount > totals.totalAmount;

  void update(VoidCallback change) {
    change();
    notifyListeners();
  }

  void setSupplier(int? id, {String? name}) => update(() {
    supplierId = id;
    supplierName = name;
  });

  void setPaid(num value) {
    paid.text = value <= 0 ? '' : AppFormat.editable(AppFormat.round2(value));
  }

  void setItemProduct(
    PurchaseInvoiceItemDraft item, {
    int? productId,
    String? newName,
  }) => update(() {
    item.productId = productId;
    item.newProductName = newName;
  });

  void addItem() => update(() {
    final item = PurchaseInvoiceItemDraft()..addListener(notifyListeners);
    _items.add(item);
  });

  void removeItem(PurchaseInvoiceItemDraft item) {
    if (_items.length <= 1) return;
    update(() => _items.remove(item));
    // بعد الفريم عشان الحقول تكون اتشالت من الشجرة الأول.
    WidgetsBinding.instance.addPostFrameCallback((_) => item.dispose());
  }

  PurchaseInvoiceRequest toRequest({required bool isDraft}) =>
      PurchaseInvoiceRequest(
        isDirect: isDirect,
        supplierId: supplierId!,
        warehouseId: isDirect ? null : warehouseId,
        invoiceDate: invoiceDate,
        dueDate: dueDate,
        taxRatePercent: taxRatePercent,
        paidAmount: paidAmount,
        treasuryId: treasuryId,
        isDraft: !isDirect && isDraft,
        autoPostInventory: autoPostInventory,
        notes: notes.text,
        representativeId: representativeId,
        items: lines,
      );

  @override
  void dispose() {
    for (final item in _items) {
      item.dispose();
    }
    taxRate.dispose();
    paid.dispose();
    notes.dispose();
    super.dispose();
  }
}
