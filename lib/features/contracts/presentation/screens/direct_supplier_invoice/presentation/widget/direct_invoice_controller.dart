import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../direct_contract/data/direct_contract_model_request.dart';
import '../../data/direct_invoice_args.dart';

/// سطر في الفاتورة لسه بيتكتب.
class DirectInvoiceLineDraft {
  DirectInvoiceLineDraft({SupplierInvoiceLine? line})
    : name = TextEditingController(text: line?.productName ?? ''),
      quantity = TextEditingController(
        text: AppFormat.editable(line?.quantity ?? 1),
      ),
      unitPrice = TextEditingController(
        text: AppFormat.editable(line?.unitPrice ?? 0),
      ),
      discount = TextEditingController(
        text: AppFormat.editable(line?.discountAmount ?? 0),
      );

  /// بيثبّت كل كارت على السطر بتاعه لما سطر قبله يتشال.
  final Key key = UniqueKey();

  final TextEditingController name;
  final TextEditingController quantity;
  final TextEditingController unitPrice;
  final TextEditingController discount;

  num? get quantityValue => AppFormat.parseNumber(quantity.text);
  num? get unitPriceValue => AppFormat.parseNumber(unitPrice.text);
  num? get discountValue => AppFormat.parseNumber(discount.text);

  num get gross => (quantityValue ?? 0) * (unitPriceValue ?? 0);

  /// أقصى خصم = `round2(qty × unitPrice)`.
  double get maxDiscount => AppFormat.round2(gross);

  double get net {
    final value = gross - (discountValue ?? 0);
    return AppFormat.round2(value < 0 ? 0 : value);
  }

  List<TextEditingController> get controllers => [
    name,
    quantity,
    unitPrice,
    discount,
  ];

  void dispose() {
    for (final controller in controllers) {
      controller.dispose();
    }
  }
}

/// حالة شاشة فاتورة المورد. **مبتحفظش أي حاجة** — بترجع
/// [SupplierInvoiceDraft] للـ wizard.
class DirectInvoiceController extends ChangeNotifier {
  DirectInvoiceController(DirectInvoiceArgs args) {
    final seed = args.seed;
    final seedSupplier = seed?.supplierId;
    supplierId = seedSupplier != null && seedSupplier > 0
        ? seedSupplier
        : args.supplierId;
    invoiceDate = DateUtils.dateOnly(
      seed?.invoiceDate ?? args.saleDate ?? DateTime.now(),
    );
    treasuryId = seed?.treasuryId;
    paid.text = AppFormat.editable(seed?.paidAmount ?? 0);
    notes.text = seed?.notes ?? '';

    final seedLines = seed?.items ?? const <SupplierInvoiceLine>[];
    if (seedLines.isEmpty) {
      _addLine(DirectInvoiceLineDraft());
    } else {
      for (final line in seedLines) {
        _addLine(DirectInvoiceLineDraft(line: line));
      }
    }
    for (final controller in [paid, notes]) {
      controller.addListener(notifyListeners);
    }
  }

  int? supplierId;
  late DateTime invoiceDate;
  final List<DirectInvoiceLineDraft> lines = [];
  int? treasuryId;
  final paid = TextEditingController();
  final notes = TextEditingController();

  final Set<Object> _touched = {};
  bool _dateTouched = false;

  // ─── الحسابات ────────────────────────────────────────────────

  double get subtotal =>
      AppFormat.round2(lines.fold<num>(0, (sum, l) => sum + l.gross));

  double get discount => AppFormat.round2(
    lines.fold<num>(0, (sum, l) => sum + (l.discountValue ?? 0)),
  );

  double get grandTotal {
    final total = subtotal - discount;
    return AppFormat.round2(total < 0 ? 0 : total);
  }

  num get paidValue => AppFormat.parseNumber(paid.text) ?? 0;

  double get remaining {
    final rest = grandTotal - paidValue;
    return AppFormat.round2(rest < 0 ? 0 : rest);
  }

  bool get paidExceeds => paidValue > grandTotal;

  // ─── الـ validation ──────────────────────────────────────────

  String? _show(Object key, String? error) =>
      _touched.contains(key) ? error : null;

  void touch(Object key) {
    if (_touched.add(key)) notifyListeners();
  }

  String? get supplierError =>
      supplierId == null ? 'common.required_field'.tr() : null;

  String? nameError(DirectInvoiceLineDraft line) {
    final name = line.name.text.trim();
    if (name.isEmpty) return 'common.required_field'.tr();
    if (name.length > 200) return 'direct_contract.validation.max_200'.tr();
    return null;
  }

  String? quantityError(DirectInvoiceLineDraft line) {
    final value = line.quantityValue;
    if (value == null) return 'common.required_field'.tr();
    return value < 0.001
        ? 'direct_contract.validation.min_quantity'.tr()
        : null;
  }

  String? unitPriceError(DirectInvoiceLineDraft line) {
    final value = line.unitPriceValue;
    if (value == null) return 'common.required_field'.tr();
    return value < 0 ? 'direct_contract.validation.non_negative'.tr() : null;
  }

  String? discountError(DirectInvoiceLineDraft line) {
    final value = line.discountValue;
    if (value == null) return 'common.required_field'.tr();
    return value < 0 ? 'direct_contract.validation.non_negative'.tr() : null;
  }

  String? get treasuryError => paidValue > 0 && treasuryId == null
      ? 'direct_invoice.treasury_required_hint'.tr()
      : null;

  String? get paidError {
    if (AppFormat.parseNumber(paid.text) == null &&
        paid.text.trim().isNotEmpty) {
      return 'direct_contract.validation.non_negative'.tr();
    }
    if (paidValue < 0) return 'direct_contract.validation.non_negative'.tr();
    if (paidExceeds) return 'direct_invoice.paid_exceeds_hint'.tr();
    return null;
  }

  // الأخطاء اللي بتظهر (بعد اللمس)، إلا المدفوع: بيظهر على طول.
  String? get visibleSupplierError => _show(#supplier, supplierError);
  String? get visibleTreasuryError => treasuryError;
  String? get visiblePaidError => paidError;
  String? visibleNameError(DirectInvoiceLineDraft l) =>
      _show((l.key, #name), nameError(l));
  String? visibleQuantityError(DirectInvoiceLineDraft l) =>
      _show((l.key, #qty), quantityError(l));
  String? visibleUnitPriceError(DirectInvoiceLineDraft l) =>
      _show((l.key, #price), unitPriceError(l));
  String? visibleDiscountError(DirectInvoiceLineDraft l) =>
      _show((l.key, #discount), discountError(l));

  bool _lineValid(DirectInvoiceLineDraft l) =>
      nameError(l) == null &&
      quantityError(l) == null &&
      unitPriceError(l) == null &&
      discountError(l) == null;

  /// المورد والأصناف كاملين.
  bool get _detailsValid => supplierError == null && lines.every(_lineValid);

  bool get isValid => _detailsValid && treasuryError == null && paidValue >= 0;

  /// زرار الاعتماد بيتقفل لو الفورم ناقص أو المدفوع أكبر من الإجمالي.
  bool get canConfirm => isValid && !paidExceeds;

  /// بيرجّع رسالة الـ toast والنوع لو فيه مشكلة.
  ({String message, bool warning})? confirmProblem() {
    if (!_detailsValid) {
      _touchAll();
      return (message: 'direct_invoice.incomplete'.tr(), warning: true);
    }
    if (paidExceeds) {
      return (message: 'direct_invoice.paid_exceeds'.tr(), warning: false);
    }
    if (paidValue > 0 && treasuryId == null) {
      return (message: 'direct_invoice.treasury_required'.tr(), warning: false);
    }
    return null;
  }

  void _touchAll() {
    _touched.add(#supplier);
    for (final line in lines) {
      _touched.addAll([
        (line.key, #name),
        (line.key, #qty),
        (line.key, #price),
        (line.key, #discount),
      ]);
    }
    notifyListeners();
  }

  // ─── التعديلات ───────────────────────────────────────────────

  void setSupplier(int? value) {
    supplierId = value;
    _touched.add(#supplier);
    notifyListeners();
  }

  void setDate(DateTime value) {
    _dateTouched = true;
    invoiceDate = DateUtils.dateOnly(value);
    notifyListeners();
  }

  /// تاريخ الفاتورة بيمشي مع تاريخ البيع لحد ما المستخدم يغيّره بنفسه.
  void followSaleDate(DateTime value) {
    if (_dateTouched) return;
    invoiceDate = DateUtils.dateOnly(value);
    notifyListeners();
  }

  void setTreasury(int? value) {
    treasuryId = value;
    notifyListeners();
  }

  void addLine() {
    _addLine(DirectInvoiceLineDraft());
    notifyListeners();
  }

  void removeLine(DirectInvoiceLineDraft line) {
    if (lines.length <= 1) return;
    lines.remove(line);
    notifyListeners();
    // الحقول لسه متركّبة لحد الفريم الجاي.
    WidgetsBinding.instance.addPostFrameCallback((_) => line.dispose());
  }

  SupplierInvoiceDraft toDraft() {
    final paidAmount = AppFormat.round2(paidValue);
    final notesText = notes.text.trim();
    return SupplierInvoiceDraft(
      supplierId: supplierId!,
      invoiceDate: invoiceDate,
      paidAmount: paidAmount,
      treasuryId: paidAmount > 0 ? treasuryId : null,
      notes: notesText.isEmpty ? null : notesText,
      items: [
        for (final line in lines)
          SupplierInvoiceLine(
            productName: line.name.text.trim(),
            quantity: AppFormat.round3(line.quantityValue ?? 0),
            unitPrice: AppFormat.round2(line.unitPriceValue ?? 0),
            discountAmount: AppFormat.round2(line.discountValue ?? 0),
          ),
      ],
    );
  }

  // ─── داخلي ───────────────────────────────────────────────────

  void _addLine(DirectInvoiceLineDraft line) {
    lines.add(line);
    for (final controller in line.controllers) {
      var last = controller.text;
      controller.addListener(() {
        if (controller.text == last) return;
        last = controller.text;
        _clampDiscount(line);
        notifyListeners();
      });
    }
  }

  /// بعد أي تغيير: الخصم بين `0` و`round2(qty × unitPrice)`. أثناء الكتابة
  /// (`2.` أو فاضي) القيمة مبتتغيرش.
  void _clampDiscount(DirectInvoiceLineDraft line) {
    final texts = [line.quantity.text, line.unitPrice.text, line.discount.text];
    if (texts.any((t) => t.trim().isEmpty || t.trim().endsWith('.'))) return;

    final value = line.discountValue;
    if (value == null) return;
    final max = line.maxDiscount;
    if (value > max) {
      line.discount.text = AppFormat.editable(max);
    } else if (value < 0) {
      line.discount.text = '0';
    }
  }

  @override
  void dispose() {
    paid.dispose();
    notes.dispose();
    for (final line in lines) {
      line.dispose();
    }
    super.dispose();
  }
}
