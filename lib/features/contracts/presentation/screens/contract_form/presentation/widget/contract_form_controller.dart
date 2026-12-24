import 'package:flutter/material.dart';

import '../../../../../../../core/enum/app_enums.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../models/contract_client_ref.dart';
import '../../../../../models/contract_details_model.dart';
import '../../data/contract_calculator.dart';
import '../../data/contract_form_model_request.dart';

/// صنف في الفورم لسه بيتكتب.
///
/// العقد العادي بيستخدم [productId] و[warehouseId]، والمباشر بيستخدم
/// [productName] و[purchasePrice]. الكمية للاتنين.
class ContractItemDraft {
  ContractItemDraft({
    this.productId,
    this.warehouseId,
    num quantity = 1,
    String productName = '',
    num? purchasePrice,
  })  : quantity = TextEditingController(text: AppFormat.editable(quantity)),
        productName = TextEditingController(text: productName),
        purchasePrice =
            TextEditingController(text: AppFormat.editable(purchasePrice));

  /// بيثبّت كل كارت على الصنف بتاعه لما صنف قبله يتشال.
  final Key key = UniqueKey();

  int? productId;
  int? warehouseId;
  final TextEditingController quantity;
  final TextEditingController productName;
  final TextEditingController purchasePrice;

  num get quantityValue => AppFormat.parseNumber(quantity.text) ?? 0;
  num get purchasePriceValue => AppFormat.parseNumber(purchasePrice.text) ?? 0;

  /// تكلفة الصنف في العقد المباشر.
  num get cost => quantityValue * purchasePriceValue;

  List<TextEditingController> get _controllers =>
      [quantity, productName, purchasePrice];

  List<Object?> get _snapshot => [
        productId,
        warehouseId,
        quantity.text.trim(),
        productName.text.trim(),
        purchasePrice.text.trim(),
      ];

  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
  }
}

/// كل حالة فورم العقد (إنشاء وتعديل، عادي ومباشر) في مكان واحد.
///
/// الخطوات بتقرا وتكتب هنا، والملخص بيتحسب لايف من [calculation]. أي
/// تغيير في نص حقل أو اختيار بيعمل `notifyListeners`. تحريك المؤشر بس
/// مش بيعمل.
class ContractFormController extends ChangeNotifier {
  ContractFormController({
    required this.isDirect,
    required this.canAssign,
    required this.canViewCost,
    this.initial,
    ContractClientRef? client,
  }) {
    final details = initial;
    if (details != null) {
      _fill(details);
    } else {
      this.client = client;
      items.add(ContractItemDraft());
      if (canAssign) representativeId = 0;
    }

    for (final controller in [
      cashPrice,
      downPayment,
      paidNow,
      profitRate,
      installmentsCount,
      customAmount,
      invoicePaid,
      invoiceNotes,
      commission,
      notes,
      for (final item in items) ...item._controllers,
    ]) {
      _watch(controller);
    }
    cashPrice.addListener(_syncPaidNow);

    _initialSnapshot = _snapshot();
    _initialInvoiceSnapshot = _invoiceSnapshot();
  }

  /// بيحدد الـ endpoint وشكل الأصناف وخطوة المورد.
  final bool isDirect;

  /// الأدمن بس بيختار المندوب والعمولة.
  final bool canAssign;

  /// المندوب مش بيستلم سعر الشراء في التفاصيل، فحقوله في تعديل العقد
  /// المباشر بتفضل فاضية ولازم يدخلها تاني — بدل ما تتبعت صفر وتمسح
  /// التكلفة الحقيقية.
  final bool canViewCost;

  /// بيانات العقد في التعديل، و`null` في الإنشاء.
  final ContractDetails? initial;

  bool get isEdit => initial != null;

  // ─── العميل ونوع الدفع ──────────────────────────────────────
  ContractClientRef? client;
  PaymentType paymentType = PaymentType.deferred;
  DateTime saleDate = DateUtils.dateOnly(DateTime.now());

  // ─── الأصناف ────────────────────────────────────────────────
  final List<ContractItemDraft> items = [];

  // ─── الدفع ──────────────────────────────────────────────────
  final cashPrice = TextEditingController();

  /// مقدم الآجل.
  final downPayment = TextEditingController();

  /// المدفوع دلوقتي في الكاش — بيمشي ورا السعر لحد ما المستخدم يعدّله.
  final paidNow = TextEditingController();
  final profitRate = TextEditingController();
  final installmentsCount = TextEditingController();
  final customAmount = TextEditingController();
  bool isCustomAmount = false;
  PaymentFrequency frequency = PaymentFrequency.monthly;
  int? treasuryId;

  /// `null` = لسه متحددش، فبياخد القيمة الافتراضية (شوف الـ getters).
  DateTime? _firstInstallmentDate;
  DateTime? _remainderDate;
  bool _paidNowEdited = false;

  // ─── المورد (المباشر بس) ────────────────────────────────────
  int? supplierId;
  bool withInvoice = false;
  final invoicePaid = TextEditingController();
  int? invoiceTreasuryId;
  final invoiceNotes = TextEditingController();

  // ─── المندوب والملاحظات ─────────────────────────────────────
  /// `0` = الإدارة. للأدمن بس.
  int? representativeId;
  final commission = TextEditingController();
  final notes = TextEditingController();

  late final List<Object?> _initialSnapshot;
  late final List<Object?> _initialInvoiceSnapshot;

  // ─── القيم المحسوبة ─────────────────────────────────────────

  num get cashPriceValue => AppFormat.parseNumber(cashPrice.text) ?? 0;
  num get downPaymentValue => AppFormat.parseNumber(downPayment.text) ?? 0;
  num get paidNowValue => AppFormat.parseNumber(paidNow.text) ?? 0;
  num get profitRateValue => AppFormat.parseNumber(profitRate.text) ?? 0;
  int get installmentsCountValue =>
      (AppFormat.parseNumber(installmentsCount.text) ?? 0).toInt();
  num get invoicePaidValue => AppFormat.parseNumber(invoicePaid.text) ?? 0;

  /// المبلغ اللي بيدخل الخزنة دلوقتي (المقدم أو المدفوع في الكاش).
  num get upfrontAmount =>
      paymentType.isCash ? paidNowValue : downPaymentValue;

  /// أول قسط — الافتراضي بعد فترة واحدة من تاريخ البيع.
  DateTime get firstInstallmentDate =>
      _firstInstallmentDate ??
      ContractCalculator.addMonths(saleDate, frequency.months);

  /// تاريخ تحصيل باقي الكاش — الافتراضي تاريخ البيع.
  DateTime get remainderDate => _remainderDate ?? saleDate;

  ContractCalculation get calculation {
    if (paymentType.isCash) {
      return ContractCalculator.cash(
        cashPrice: cashPriceValue,
        paidNow: paidNowValue,
        remainderDate: remainderDate,
      );
    }

    final custom = AppFormat.parseNumber(customAmount.text);
    return ContractCalculator.deferred(
      cashPrice: cashPriceValue,
      downPayment: downPaymentValue,
      profitRate: profitRateValue,
      installmentsCount: installmentsCountValue,
      frequency: frequency,
      firstInstallmentDate: firstInstallmentDate,
      customAmount: isCustomAmount && custom != null && custom > 0
          ? custom
          : null,
    );
  }

  /// تكلفة أصناف العقد المباشر = إجمالي فاتورة المورد.
  num get totalCost => items.fold<num>(0, (sum, item) => sum + item.cost);

  /// الربح المتوقع في العقد المباشر = إجمالي العقد − التكلفة.
  num get expectedProfit => calculation.total - totalCost;

  /// الفاتورة القديمة في التعديل — مينفعش تتشال من هنا.
  ContractSupplierInvoice? get existingInvoice => initial?.supplierInvoice;

  bool get isDirty => !_listEquals(_snapshot(), _initialSnapshot);

  // ─── التعديلات ──────────────────────────────────────────────

  void setClient(ContractClientRef value) => _update(() => client = value);

  void setPaymentType(PaymentType value) =>
      _update(() => paymentType = value);

  void setSaleDate(DateTime value) =>
      _update(() => saleDate = DateUtils.dateOnly(value));

  void setFrequency(PaymentFrequency value) =>
      _update(() => frequency = value);

  void setFirstInstallmentDate(DateTime value) =>
      _update(() => _firstInstallmentDate = DateUtils.dateOnly(value));

  void setRemainderDate(DateTime value) =>
      _update(() => _remainderDate = DateUtils.dateOnly(value));

  void setCustomAmount(bool value) {
    _update(() {
      isCustomAmount = value;
      // بيبدأ بالقيمة المحسوبة عشان المستخدم يعدّل عليها.
      if (value && customAmount.text.trim().isEmpty) {
        final amount = calculation.installmentAmount;
        if (amount > 0) customAmount.text = AppFormat.editable(amount);
      }
    });
  }

  void setTreasury(int? value) => _update(() => treasuryId = value);

  void setSupplier(int? value) => _update(() {
        supplierId = value;
        if (value == null && existingInvoice == null) withInvoice = false;
      });

  void setWithInvoice(bool value) => _update(() => withInvoice = value);

  void setInvoiceTreasury(int? value) =>
      _update(() => invoiceTreasuryId = value);

  void setRepresentative(int? value) =>
      _update(() => representativeId = value ?? 0);

  void setItemProduct(ContractItemDraft item, int? value) =>
      _update(() => item.productId = value);

  void setItemWarehouse(ContractItemDraft item, int? value) =>
      _update(() => item.warehouseId = value);

  /// بينادى من الحقل نفسه بس، عشان المزامنة مع السعر تقف لما المستخدم
  /// يكتب رقم بإيده.
  void markPaidNowEdited() => _paidNowEdited = true;

  void addItem() {
    final item = ContractItemDraft(
      // المخزن غالباً واحد لكل الأصناف.
      warehouseId: items.isEmpty ? null : items.last.warehouseId,
    );
    item._controllers.forEach(_watch);
    _update(() => items.add(item));
  }

  void removeItem(ContractItemDraft item) {
    if (items.length <= 1) return;
    _update(() => items.remove(item));
    // الحقول لسه متركّبة لحد الفريم الجاي.
    WidgetsBinding.instance.addPostFrameCallback((_) => item.dispose());
  }

  // ─── الطلب ──────────────────────────────────────────────────

  ContractFormRequest toRequest() {
    final isCash = paymentType.isCash;
    final calc = calculation;
    final notesText = notes.text.trim();

    return ContractFormRequest(
      isDirect: isDirect,
      clientId: client!.id,
      paymentType: paymentType,
      warehouseItems: isDirect
          ? const []
          : [
              for (final item in items)
                WarehouseItemRequest(
                  productId: item.productId!,
                  warehouseId: item.warehouseId!,
                  quantity: item.quantityValue,
                ),
            ],
      directItems: isDirect
          ? [
              for (final item in items)
                DirectItemRequest(
                  productName: item.productName.text.trim(),
                  purchasePrice: item.purchasePriceValue,
                  quantity: item.quantityValue,
                ),
            ]
          : const [],
      dateOfSale: saleDate,
      cashPrice: cashPriceValue,
      downPayment: upfrontAmount,
      profitRate: profitRateValue,
      installmentsCount: installmentsCountValue,
      installmentAmount: calc.installmentAmount,
      isCustomInstallmentAmount: isCustomAmount,
      paymentFrequency: frequency,
      firstInstallmentDate: isCash ? remainderDate : firstInstallmentDate,
      treasuryId: treasuryId,
      representativeId: canAssign ? (representativeId ?? 0) : null,
      // فاضية = النسبة الافتراضية للمندوب (أو الحالية في التعديل).
      representativeCommissionPercent:
          canAssign ? AppFormat.parseNumber(commission.text) : null,
      notes: notesText.isEmpty ? null : notesText,
      supplierId: isDirect ? supplierId : null,
      supplierInvoice: _invoiceRequest(),
    );
  }

  /// في التعديل، لو الفاتورة القديمة موجودة ومفيش حاجة تخصها اتغيّرت،
  /// مش بنبعتها فالسيرفر بيسيبها زي ما هي.
  SupplierInvoiceRequest? _invoiceRequest() {
    final supplier = supplierId;
    if (!isDirect || !withInvoice || supplier == null) return null;
    if (existingInvoice != null &&
        _listEquals(_invoiceSnapshot(), _initialInvoiceSnapshot)) {
      return null;
    }

    final paid = invoicePaidValue;
    final notesText = invoiceNotes.text.trim();
    return SupplierInvoiceRequest(
      supplierId: supplier,
      paidAmount: paid,
      treasuryId: paid > 0 ? invoiceTreasuryId : null,
      notes: notesText.isEmpty ? null : notesText,
    );
  }

  // ─── داخلي ──────────────────────────────────────────────────

  void _fill(ContractDetails details) {
    final contract = details.contract;

    client = ContractClientRef(
      id: details.client.id,
      name: details.client.fullName,
      phone: details.client.phoneNumber,
    );
    paymentType = contract.paymentType == PaymentType.unknown
        ? PaymentType.deferred
        : contract.paymentType;
    if (contract.dateOfSale != null) {
      saleDate = DateUtils.dateOnly(contract.dateOfSale!);
    }

    items.addAll([
      for (final item in details.items)
        ContractItemDraft(
          productId: item.productId,
          warehouseId: item.warehouseId,
          quantity: item.quantity,
          productName: item.productName,
          purchasePrice: isDirect && canViewCost ? item.purchasePrice : null,
        ),
    ]);
    if (items.isEmpty) items.add(ContractItemDraft());

    cashPrice.text = AppFormat.editable(contract.cashPrice);
    treasuryId = contract.treasuryId;

    if (paymentType.isCash) {
      paidNow.text = AppFormat.editable(contract.downPayment);
      _paidNowEdited = true;
      _remainderDate = _dateOnly(contract.firstInstallmentDate);
    } else {
      // لو اتحوّل لكاش، المدفوع بيبدأ بالسعر كله.
      paidNow.text = cashPrice.text;
      downPayment.text = AppFormat.editable(contract.downPayment);
      profitRate.text = AppFormat.editable(contract.profitRate);
      installmentsCount.text = '${contract.installmentsCount}';
      if (contract.paymentFrequency != PaymentFrequency.unknown) {
        frequency = contract.paymentFrequency;
      }
      _firstInstallmentDate = _dateOnly(contract.firstInstallmentDate);
      _fillCustomAmount(contract);
    }

    if (canAssign) representativeId = details.representative?.id ?? 0;
    notes.text = contract.notes ?? '';

    if (isDirect) {
      supplierId = details.supplier?.id ?? contract.supplierId;
      final invoice = details.supplierInvoice;
      if (invoice != null) {
        withInvoice = true;
        invoicePaid.text = AppFormat.editable(invoice.paidAmount);
        invoiceTreasuryId = invoice.treasuryId;
      }
    }
  }

  /// الـ API مش بيرجّع `isCustomInstallmentAmount`، فبنعرفه بالمقارنة:
  /// لو القسط المحفوظ مختلف عن المحسوب يبقى كان متحدد يدوي.
  void _fillCustomAmount(ContractInfo contract) {
    final computed = ContractCalculator.deferred(
      cashPrice: contract.cashPrice,
      downPayment: contract.downPayment,
      profitRate: contract.profitRate,
      installmentsCount: contract.installmentsCount,
      frequency: frequency,
      firstInstallmentDate: null,
    ).installmentAmount;

    if ((contract.installmentAmount - computed).abs() > 0.01) {
      isCustomAmount = true;
      customAmount.text = AppFormat.editable(contract.installmentAmount);
    }
  }

  void _syncPaidNow() {
    if (_paidNowEdited || paidNow.text == cashPrice.text) return;
    paidNow.text = cashPrice.text;
  }

  /// بيبلّغ بس لما النص نفسه يتغيّر، مش لما المؤشر يتحرك.
  void _watch(TextEditingController controller) {
    var last = controller.text;
    controller.addListener(() {
      if (controller.text == last) return;
      last = controller.text;
      notifyListeners();
    });
  }

  void _update(VoidCallback change) {
    change();
    notifyListeners();
  }

  List<Object?> _snapshot() => [
        client?.id,
        paymentType,
        saleDate,
        items.length,
        for (final item in items) ..._itemSnapshot(item),
        cashPrice.text.trim(),
        downPayment.text.trim(),
        paidNow.text.trim(),
        profitRate.text.trim(),
        installmentsCount.text.trim(),
        isCustomAmount,
        customAmount.text.trim(),
        frequency,
        _firstInstallmentDate,
        _remainderDate,
        treasuryId,
        representativeId,
        commission.text.trim(),
        notes.text.trim(),
        ..._invoiceSnapshot(),
        withInvoice,
      ];

  /// كل اللي بيأثر على فاتورة المورد — الأصناف منها لأن إجمالي الفاتورة
  /// بيتحسب منها.
  List<Object?> _invoiceSnapshot() => [
        supplierId,
        invoicePaid.text.trim(),
        invoiceTreasuryId,
        invoiceNotes.text.trim(),
        items.length,
        for (final item in items) ..._itemSnapshot(item),
      ];

  static List<Object?> _itemSnapshot(ContractItemDraft item) => item._snapshot;

  static DateTime? _dateOnly(DateTime? date) =>
      date == null ? null : DateUtils.dateOnly(date);

  static bool _listEquals(List<Object?> a, List<Object?> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  void dispose() {
    for (final controller in [
      cashPrice,
      downPayment,
      paidNow,
      profitRate,
      installmentsCount,
      customAmount,
      invoicePaid,
      invoiceNotes,
      commission,
      notes,
    ]) {
      controller.dispose();
    }
    for (final item in items) {
      item.dispose();
    }
    super.dispose();
  }
}
