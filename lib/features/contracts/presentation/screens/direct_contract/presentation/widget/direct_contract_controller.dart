import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../../core/enum/app_enums.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../models/contract_details_model.dart';
import '../../../contract_form/data/contract_calculator.dart';
import '../../../direct_supplier_invoice/data/direct_invoice_args.dart';
import '../../../direct_supplier_invoice/presentation/widget/direct_invoice_controller.dart';
import '../../data/direct_contract_math.dart';
import '../../data/direct_contract_model_request.dart';

/// خطوات الـ wizard.
enum DirectContractStep {
  client('direct_contract.step.client'),
  items('direct_contract.step.items'),
  payment('direct_contract.step.payment'),
  review('direct_contract.step.review');

  const DirectContractStep(this._key);

  final String _key;

  String get title => _key.tr();
}

/// حقول الفورم — كل حقل تبع خطوة، و[labelKey] هو اللي بيظهر في
/// "يرجى مراجعة الحقل: …".
enum DirectField {
  paymentType(DirectContractStep.client, 'contract_type'),
  clientId(DirectContractStep.client, 'client'),
  representativeId(DirectContractStep.client, null),
  representativeCommissionPercent(DirectContractStep.client, 'commission'),
  dateOfSale(DirectContractStep.client, 'sale_date'),
  items(DirectContractStep.items, 'items'),
  supplierId(DirectContractStep.items, null),
  cashPrice(DirectContractStep.payment, 'cash_price'),
  treasuryId(DirectContractStep.payment, 'treasury'),
  downPayment(DirectContractStep.payment, 'down_payment'),
  firstInstallmentDate(DirectContractStep.payment, 'first_installment'),
  notes(DirectContractStep.payment, null),
  profitRate(DirectContractStep.payment, 'profit_rate'),
  installmentsCount(DirectContractStep.payment, 'installments_count'),
  installmentAmount(DirectContractStep.payment, null),
  paymentFrequency(DirectContractStep.payment, 'frequency');

  const DirectField(this.step, this._labelKey);

  final DirectContractStep step;
  final String? _labelKey;

  String get label => 'direct_contract.field.${_labelKey ?? name}'.tr();

  /// حقول الآجل بس — في الكاش بتتقفل، فمبيتعملهاش validation ومبتتبعتش.
  bool get isDeferredOnly =>
      this == profitRate ||
      this == installmentsCount ||
      this == installmentAmount ||
      this == paymentFrequency;
}

/// حالة شاشة "عقد بيع مباشر" (إنشاء وتعديل) ومنطقها كله.
///
/// الـ widgets بتقرا وتكتب هنا. أي تغيير بيعمل `notifyListeners`، والقسط
/// التلقائي والملخص بيتحسبوا لايف. مفيش أي حفظ بين الخطوات — الإرسال
/// مرة واحدة من "مراجعة".
///
/// في الإنشاء فاتورة المورد بتتكتب جوه خطوة "الأصناف" نفسها ([invoiceForm])
/// والعقد بياخد منها الأصناف والمورد لايف — مفيش "اعتماد" منفصل.
class DirectContractController extends ChangeNotifier {
  DirectContractController({
    required this.isAdmin,
    this.initial,
    int? clientId,
    this.onRepresentativeSelected,
  }) {
    for (final controller in _textControllers) {
      _watch(controller);
    }

    final details = initial;
    if (details != null) {
      _prefill(details);
    } else {
      this.clientId = clientId;
      invoiceForm = DirectInvoiceController(
        DirectInvoiceArgs(saleDate: dateOfSale),
      )..addListener(_syncInvoice);
    }
  }

  /// الأدمن (أي دور غير المندوب) بس هو اللي بيحدد نسبة المندوب.
  final bool isAdmin;

  /// العقد في التعديل، و`null` في الإنشاء.
  final ContractDetails? initial;

  /// بينادى لما الأدمن يختار مندوب (مش أثناء ملء التعديل) — الـ view بيجيب
  /// النسبة الافتراضية وبيرجّعها لـ [applyRepresentativeRate].
  final ValueChanged<int>? onRepresentativeSelected;

  bool get isEdit => initial != null;
  int? get contractId => initial?.id;

  static const List<PaymentFrequency> frequencies = [
    PaymentFrequency.monthly,
    PaymentFrequency.bimonthly,
    PaymentFrequency.quarterly,
    PaymentFrequency.semiAnnual,
  ];

  static DateTime get _today => DateUtils.dateOnly(DateTime.now());

  // ─── الـ wizard ──────────────────────────────────────────────
  int stepIndex = 0;
  int maxReached = 0;

  DirectContractStep get step => DirectContractStep.values[stepIndex];
  bool get isLastStep => stepIndex == DirectContractStep.values.length - 1;

  // ─── الفورم ──────────────────────────────────────────────────
  PaymentType paymentType = PaymentType.deferred;
  int? clientId;
  DateTime dateOfSale = _today;

  /// `null` = الإدارة.
  int? representativeId;
  final commission = TextEditingController();
  int? supplierId;
  List<DirectContractItem> items = const [DirectContractItem.empty];

  final cashPrice = TextEditingController();

  /// الآجل: المقدم. الكاش: المدفوع.
  final downPayment = TextEditingController();
  final profitRate = TextEditingController(text: '20');
  final installmentsCount = TextEditingController(text: '12');

  /// قيمة القسط لما يكون مخصص.
  final customInstallment = TextEditingController();
  bool isCustomInstallmentAmount = false;
  PaymentFrequency paymentFrequency = PaymentFrequency.monthly;

  /// الآجل: أول قسط. الكاش: تاريخ تحصيل الباقي.
  DateTime firstInstallmentDate = ContractCalculator.addMonths(_today, 1);
  int? treasuryId;
  final notes = TextEditingController();

  /// فورم الفاتورة جوه خطوة الأصناف — في الإنشاء بس، و`null` في التعديل.
  DirectInvoiceController? invoiceForm;

  /// آخر سعر كاش اتملى تلقائي من إجمالي الفاتورة.
  String? _autoCashPrice;

  /// الفاتورة اللي هتتبعت مع العقد (`null` = مش هتتبعت).
  SupplierInvoiceDraft? invoiceDraft;

  /// الفاتورة المربوطة بالعقد (التعديل بس).
  ContractSupplierInvoice? linkedInvoice;

  /// أسماء من تفاصيل العقد لحد ما القوايم تتحمّل.
  String? clientFallbackName;
  String? representativeFallbackName;
  String? supplierFallbackName;

  /// قيمة القسط من السيرفر في التعديل — بتفضل زي ما هي لحد أول تعديل.
  num? _serverInstallment;
  bool _prefilling = false;
  bool _dirty = false;
  final Set<DirectField> _touched = {};

  List<TextEditingController> get _textControllers => [
    commission,
    cashPrice,
    downPayment,
    profitRate,
    installmentsCount,
    customInstallment,
    notes,
  ];

  // ─── قيم محسوبة ──────────────────────────────────────────────

  bool get isCash => paymentType.isCash;
  bool get isDirty => _dirty;

  num? get cashPriceValue => AppFormat.parseNumber(cashPrice.text);
  num? get downPaymentValue => AppFormat.parseNumber(downPayment.text);
  num? get commissionValue => AppFormat.parseNumber(commission.text);
  num get profitRateValue => AppFormat.parseNumber(profitRate.text) ?? 0;
  int get installmentsCountValue =>
      (AppFormat.parseNumber(installmentsCount.text) ?? 0).toInt();

  /// نسبة المندوب بتظهر بس للأدمن ولما يكون فيه مندوب.
  bool get showCommission => isAdmin && representativeId != null;

  bool get hasInvoice => invoiceDraft != null || linkedInvoice != null;
  bool get hasNamedItem => items.any((item) => item.hasName);

  double get autoInstallment => DirectContractMath.autoInstallment(
    cashPrice: cashPriceValue ?? 0,
    downPayment: downPaymentValue ?? 0,
    profitRate: profitRateValue,
    installmentsCount: installmentsCountValue,
  );

  /// قيمة القسط الفعلية اللي بتتبعت وبتتعرض.
  num get installmentAmount {
    if (isCash) return 0;
    if (isCustomInstallmentAmount) {
      return AppFormat.parseNumber(customInstallment.text) ?? 0;
    }
    return _serverInstallment ?? autoInstallment;
  }

  DirectContractSummary get summary => DirectContractMath.summary(
    isCash: isCash,
    cashPrice: cashPriceValue ?? 0,
    downPayment: downPaymentValue ?? 0,
    profitRate: profitRateValue,
    installmentsCount: installmentsCountValue,
    items: items,
  );

  /// القسط الأخير لما القسط مخصص، و`null` غير كده.
  double? get lastInstallment {
    if (isCash || !isCustomInstallmentAmount) return null;
    return DirectContractMath.lastInstallment(
      totalAmount: summary.totalAmount,
      installmentsCount: installmentsCountValue,
      installmentAmount: installmentAmount,
    );
  }

  bool get hasNegativeLastInstallment => (lastInstallment ?? 0) < 0;

  /// باقي الكاش = `max(0, cashPrice − downPayment)`.
  num get cashRemaining {
    final rest = (cashPriceValue ?? 0) - (downPaymentValue ?? 0);
    return rest < 0 ? 0 : rest;
  }

  /// الكاش: المدفوع أكبر من السعر.
  bool get isCashOverpaid =>
      isCash && (downPaymentValue ?? 0) > (cashPriceValue ?? 0);

  // ─── الـ validation ──────────────────────────────────────────

  bool isEnabled(DirectField field) {
    if (field.isDeferredOnly) return !isCash;
    if (field == DirectField.representativeCommissionPercent) {
      return showCommission;
    }
    return true;
  }

  /// رسالة الخطأ بعد ما الحقل يتلمس بس.
  String? visibleError(DirectField field) =>
      _touched.contains(field) && isEnabled(field) ? errorOf(field) : null;

  String? errorOf(DirectField field) {
    String? required(Object? value) =>
        value == null ? 'common.required_field'.tr() : null;

    switch (field) {
      case DirectField.clientId:
        return required(clientId);
      case DirectField.treasuryId:
        return required(treasuryId);
      case DirectField.representativeCommissionPercent:
        if (commission.text.trim().isEmpty) return null;
        final value = commissionValue;
        return value == null || value < 0 || value > 100
            ? 'direct_contract.validation.percent'.tr()
            : null;
      case DirectField.items:
        return items.every(_validItem)
            ? null
            : 'direct_contract.validation.items'.tr();
      case DirectField.cashPrice:
        final value = cashPriceValue;
        if (value == null) return required(null);
        return value < 0.01
            ? 'direct_contract.validation.min_price'.tr()
            : null;
      case DirectField.downPayment:
        final value = downPaymentValue;
        if (value == null) return required(null);
        return value < 0
            ? 'direct_contract.validation.non_negative'.tr()
            : null;
      case DirectField.profitRate:
        final value = AppFormat.parseNumber(profitRate.text);
        if (value == null) return required(null);
        return value < 0 || value > 100
            ? 'direct_contract.validation.percent'.tr()
            : null;
      case DirectField.installmentsCount:
        final value = AppFormat.parseNumber(installmentsCount.text);
        if (value == null) return required(null);
        return value != value.truncate() || value < 1 || value > 120
            ? 'direct_contract.validation.installments_range'.tr()
            : null;
      case DirectField.paymentType:
      case DirectField.dateOfSale:
      case DirectField.representativeId:
      case DirectField.supplierId:
      case DirectField.firstInstallmentDate:
      case DirectField.notes:
      case DirectField.installmentAmount:
      case DirectField.paymentFrequency:
        return null;
    }
  }

  static bool _validItem(DirectContractItem item) {
    final name = item.productName.trim();
    return name.isNotEmpty &&
        name.length <= 200 &&
        item.purchasePrice >= 0 &&
        item.quantity >= 0.001;
  }

  /// أول حقل غلط (مفتوح ومش صالح) في [step].
  DirectField? firstInvalid(DirectContractStep step) {
    for (final field in DirectField.values) {
      if (field.step == step && isEnabled(field) && errorOf(field) != null) {
        return field;
      }
    }
    return null;
  }

  void touch(DirectField field) {
    if (_touched.add(field)) notifyListeners();
  }

  /// بيتأكد من [step]، ويرجّع رسالة الـ toast لو فيه مشكلة.
  String? checkStep(DirectContractStep step) {
    final form = invoiceForm;
    if (step == DirectContractStep.items && form != null) {
      return form.confirmProblem()?.message;
    }
    if (step == DirectContractStep.items && !hasNamedItem) {
      return 'direct_contract.msg.add_invoice_first'.tr();
    }

    final invalid = firstInvalid(step);
    if (invalid != null) {
      _touched.addAll(DirectField.values.where((f) => f.step == step));
      notifyListeners();
      return 'direct_contract.msg.review_field'.tr(
        namedArgs: {'label': invalid.label},
      );
    }

    if (step == DirectContractStep.payment) {
      if (isCashOverpaid) return 'direct_contract.msg.cash_overpaid'.tr();
      if (hasNegativeLastInstallment) {
        return 'direct_contract.msg.negative_last'.tr();
      }
    }
    return null;
  }

  /// قبل الإرسال: الخطوات كلها بالترتيب، وبعدها الفاتورة. بيرجّع الخطوة
  /// اللي فيها المشكلة والرسالة.
  ({DirectContractStep step, String message})? validateAll() {
    for (final step in DirectContractStep.values) {
      if (step == DirectContractStep.items && invoiceForm != null) {
        final problem = invoiceForm!.confirmProblem();
        if (problem != null) return (step: step, message: problem.message);
        continue;
      }
      final invalid = firstInvalid(step);
      if (invalid == null) continue;
      _touched.addAll(DirectField.values.where((f) => f.step == step));
      return (
        step: step,
        message: 'direct_contract.msg.review_field'.tr(
          namedArgs: {'label': invalid.label},
        ),
      );
    }

    if (isCashOverpaid) {
      return (
        step: DirectContractStep.payment,
        message: 'direct_contract.msg.cash_overpaid'.tr(),
      );
    }
    if (hasNegativeLastInstallment) {
      return (
        step: DirectContractStep.payment,
        message: 'direct_contract.msg.negative_last'.tr(),
      );
    }

    final draft = invoiceDraft;
    if (draft != null) {
      final key = draft.supplierId <= 0
          ? 'invoice_supplier'
          : draft.paidAmount < 0
          ? 'invoice_paid_negative'
          : draft.paidAmount > draft.grandTotal
          ? 'invoice_paid_exceeds'
          : draft.paidAmount > 0 && draft.treasuryId == null
          ? 'invoice_treasury'
          : null;
      if (key != null) {
        return (
          step: DirectContractStep.items,
          message: 'direct_contract.msg.$key'.tr(),
        );
      }
    }
    return null;
  }

  // ─── التنقل ──────────────────────────────────────────────────

  /// بيروح لـ [index] من غير validation (السابق / الضغط على الـ stepper).
  void goTo(int index) {
    if (index < 0 || index >= DirectContractStep.values.length) return;
    if (index > stepIndex && step == DirectContractStep.items) {
      _fillCashPrice();
    }
    stepIndex = index;
    if (index > maxReached) maxReached = index;
    notifyListeners();
  }

  /// "التالي": بيرجّع رسالة الـ toast لو الخطوة فيها مشكلة.
  String? next() {
    final message = checkStep(step);
    if (message != null) return message;
    goTo(stepIndex + 1);
    return null;
  }

  /// سعر الكاش بيبدأ بإجمالي الفاتورة، وبيتحدّث معاه لحد ما المستخدم يكتب
  /// سعر تاني.
  void _fillCashPrice() {
    final form = invoiceForm;
    if (form == null || form.grandTotal <= 0) return;
    final untouched =
        (cashPriceValue ?? 0) == 0 || cashPrice.text == _autoCashPrice;
    if (!untouched) return;
    cashPrice.text = _autoCashPrice = AppFormat.editable(form.grandTotal);
  }

  /// كل تعديل في فورم الفاتورة بيتنقل للعقد على طول. الفاتورة الناقصة
  /// مبتتبعتش — [checkStep] بيمنع إنك تعدّي بيها.
  void _syncInvoice() {
    final form = invoiceForm!;
    _update(() {
      invoiceDraft = form.canConfirm ? form.toDraft() : null;
      supplierId = form.supplierId;
      items = [
        for (final line in form.lines)
          DirectContractItem(
            productName: line.name.text.trim(),
            purchasePrice: line.unitPriceValue ?? 0,
            quantity: line.quantityValue ?? 0,
          ),
      ];
    });
  }

  // ─── التعديلات ───────────────────────────────────────────────

  void setPaymentType(PaymentType value) {
    if (value == paymentType || isEdit) return;
    _update(() {
      paymentType = value;
      if (_prefilling) return;
      if (value.isCash) {
        // الافتراضي: مدفوع بالكامل.
        downPayment.text = cashPrice.text.trim();
      } else {
        // المقدم بيبدأ فاضي.
        downPayment.clear();
      }
    });
  }

  void setClient(int? value) => _update(() {
    clientId = value;
    _touched.add(DirectField.clientId);
  });

  void setDateOfSale(DateTime value) {
    _update(() => dateOfSale = DateUtils.dateOnly(value));
    invoiceForm?.followSaleDate(dateOfSale);
  }

  void setRepresentative(int? value) {
    _update(() {
      representativeId = value;
      if (value == null || !isAdmin) commission.clear();
    });
    if (!_prefilling && isAdmin && value != null) {
      onRepresentativeSelected?.call(value);
    }
  }

  /// النسبة الافتراضية وصلت — بتتجاهل لو المستخدم غيّر المندوب بعدها.
  void applyRepresentativeRate(int representativeId, num? rate) {
    if (representativeId != this.representativeId || !isAdmin) return;
    commission.text = AppFormat.editable(rate);
  }

  void setSupplier(int? value) {
    if (invoiceDraft != null || linkedInvoice != null) return;
    _update(() => supplierId = value);
  }

  void setTreasury(int? value) => _update(() {
    treasuryId = value;
    _touched.add(DirectField.treasuryId);
  });

  void setFrequency(PaymentFrequency value) =>
      _update(() => paymentFrequency = value);

  void setFirstInstallmentDate(DateTime value) =>
      _update(() => firstInstallmentDate = DateUtils.dateOnly(value));

  void setCustomInstallment(bool value) {
    _update(() {
      if (value) {
        final current = AppFormat.parseNumber(customInstallment.text) ?? 0;
        if (current <= 0) {
          customInstallment.text = AppFormat.editable(
            _serverInstallment ?? autoInstallment,
          );
        }
      }
      isCustomInstallmentAmount = value;
    });
  }

  void removeItem(int index) {
    if (items.length <= 1) return;
    _update(() => items = [...items]..removeAt(index));
  }

  // ─── فاتورة المورد (التعديل) ─────────────────────────────────

  /// القيمة اللي شاشة الفاتورة بتفتح بيها.
  SupplierInvoiceDraft? get invoiceSeed {
    final draft = invoiceDraft;
    if (draft != null) return draft;

    final linked = linkedInvoice;
    if (linked == null) return null;
    return SupplierInvoiceDraft(
      supplierId: linked.supplierId ?? supplierId ?? 0,
      invoiceDate: dateOfSale,
      paidAmount: linked.paidAmount,
      treasuryId: linked.treasuryId,
      items: [
        for (final item in items)
          if (item.hasName)
            SupplierInvoiceLine(
              productName: item.productName,
              quantity: item.quantity,
              unitPrice: item.purchasePrice,
            ),
      ],
    );
  }

  /// الفاتورة المعدّلة رجعت من شاشتها: الأصناف والمورد بيتبنوا منها.
  void applyInvoiceDraft(SupplierInvoiceDraft draft) {
    _update(() {
      invoiceDraft = draft;
      items = [
        for (final line in draft.items)
          DirectContractItem(
            productName: line.productName,
            purchasePrice: line.unitPrice,
            quantity: line.quantity,
          ),
      ];
      if (items.isEmpty) items = const [DirectContractItem.empty];
      supplierId = draft.supplierId;
      if ((cashPriceValue ?? 0) == 0) {
        cashPrice.text = draft.grandTotal > 0
            ? AppFormat.editable(draft.grandTotal)
            : '';
      }
    });
  }

  /// "تجاهل التعديل": الفاتورة المربوطة بتفضل، والأصناف والمورد بيرجعوا زي
  /// ما كانوا في العقد.
  void removeInvoiceDraft() {
    final details = initial;
    if (details == null) return;
    _update(() {
      invoiceDraft = null;
      items = _itemsOf(details);
      supplierId = details.supplierInvoice?.supplierId ?? details.supplier?.id;
    });
  }

  // ─── الطلب ───────────────────────────────────────────────────

  DirectContractRequest toRequest() {
    final cash = isCash;

    return DirectContractRequest(
      clientId: clientId!,
      items: items,
      paymentType: paymentType,
      dateOfSale: dateOfSale,
      cashPrice: cashPriceValue ?? 0,
      treasuryId: treasuryId!,
      downPayment: downPaymentValue,
      profitRate: profitRateValue,
      installmentsCount: installmentsCountValue,
      installmentAmount: installmentAmount,
      paymentFrequency: paymentFrequency,
      isCustomInstallmentAmount: !cash && isCustomInstallmentAmount,
      // الكاش: تاريخ تحصيل الباقي.
      firstInstallmentDate: firstInstallmentDate,
      representativeId: representativeId,
      representativeCommissionPercent: commissionValue,
      includeCommission: isAdmin,
      notes: notes.text,
      supplierId: supplierId,
      supplierInvoice: invoiceDraft,
    );
  }

  // ─── ملء التعديل ─────────────────────────────────────────────

  /// أثناء الملء الـ side-effects (حساب القسط، نسبة المندوب، المقدم مع
  /// النوع) مبتشتغلش.
  void _prefill(ContractDetails details) {
    _prefilling = true;
    final contract = details.contract;

    paymentType = contract.paymentType.isCash
        ? PaymentType.cash
        : PaymentType.deferred;
    clientId = details.client.id;
    clientFallbackName = details.client.fullName;
    if (contract.dateOfSale != null) {
      dateOfSale = DateUtils.dateOnly(contract.dateOfSale!);
    }

    final rep = details.representative;
    representativeId = rep == null || rep.id == 0 ? null : rep.id;
    representativeFallbackName = rep?.fullName;
    if (isAdmin && representativeId != null) {
      commission.text = AppFormat.editable(
        contract.representativeCommissionPercent,
      );
    }

    invoiceDraft = null;
    linkedInvoice = details.supplierInvoice;
    supplierId = details.supplierInvoice?.supplierId ?? details.supplier?.id;
    supplierFallbackName = details.supplier?.fullName;
    items = _itemsOf(details);

    cashPrice.text = AppFormat.editable(contract.cashPrice);
    downPayment.text = AppFormat.editable(contract.downPayment);
    treasuryId = contract.treasuryId;
    notes.text = contract.notes ?? '';
    firstInstallmentDate = contract.firstInstallmentDate == null
        ? ContractCalculator.addMonths(_today, 1)
        : DateUtils.dateOnly(contract.firstInstallmentDate!);

    if (!isCash) {
      profitRate.text = AppFormat.editable(contract.profitRate);
      installmentsCount.text = '${contract.installmentsCount}';
      if (frequencies.contains(contract.paymentFrequency)) {
        paymentFrequency = contract.paymentFrequency;
      }
      // قيمة السيرفر بالظبط، لحد أول تعديل.
      _serverInstallment = contract.installmentAmount;
      isCustomInstallmentAmount =
          contract.isCustomInstallmentAmount ?? _looksCustom(contract);
      if (isCustomInstallmentAmount) {
        customInstallment.text = AppFormat.editable(contract.installmentAmount);
      }
    }

    _prefilling = false;
  }

  /// النسخ القديمة من الـ API مش بترجع `isCustomInstallmentAmount`، فبنقارن
  /// القسط المحفوظ بالمحسوب.
  static bool _looksCustom(ContractInfo contract) {
    final computed = DirectContractMath.autoInstallment(
      cashPrice: contract.cashPrice,
      downPayment: contract.downPayment,
      profitRate: contract.profitRate,
      installmentsCount: contract.installmentsCount,
    );
    return (contract.installmentAmount - computed).abs() > 0.01;
  }

  static List<DirectContractItem> _itemsOf(ContractDetails details) {
    final list = [
      for (final item in details.items)
        DirectContractItem(
          productName: item.productName,
          purchasePrice: item.purchasePrice,
          quantity: item.quantity,
        ),
    ];
    return list.isEmpty ? const [DirectContractItem.empty] : list;
  }

  // ─── داخلي ───────────────────────────────────────────────────

  /// بيبلّغ بس لما النص نفسه يتغيّر، مش لما المؤشر يتحرك.
  void _watch(TextEditingController controller) {
    var last = controller.text;
    controller.addListener(() {
      if (controller.text == last) return;
      last = controller.text;
      _onChanged();
      notifyListeners();
    });
  }

  void _update(VoidCallback change) {
    change();
    _onChanged();
    notifyListeners();
  }

  /// أي تعديل من المستخدم بيرجّع القسط للحساب التلقائي.
  void _onChanged() {
    if (_prefilling) return;
    _serverInstallment = null;
    _dirty = true;
  }

  @override
  void dispose() {
    invoiceForm?.dispose();
    for (final controller in _textControllers) {
      controller.dispose();
    }
    super.dispose();
  }
}
