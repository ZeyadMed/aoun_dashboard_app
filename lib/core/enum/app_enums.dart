import 'package:easy_localization/easy_localization.dart';

/// ─────────────────────────────────────────────────────────────
/// الـ enums المشتركة اللي السيرفر بيرجعها كـ string.
///
/// القاعدة في كل الـ enums هنا: `fromApi` بترجع قيمة افتراضية آمنة
/// بدل ما ترمي exception، عشان أي قيمة جديدة من الـ API متكسرش الشاشة.
///
/// القيم (`apiValue`) مطابقة لـ swagger الـ backend بالظبط.
/// ─────────────────────────────────────────────────────────────

/// بتدوّر على القيمة اللي `apiValue` بتاعها بيساوي [value] (من غير حساسية
/// لحالة الحروف)، وبترجع [fallback] لو مش موجودة.
T _fromApi<T extends Enum>(
  List<T> values,
  dynamic value,
  String Function(T e) apiValueOf,
  T fallback,
) {
  final raw = value?.toString().trim();
  if (raw == null || raw.isEmpty) return fallback;
  return values.firstWhere(
    (e) =>
        apiValueOf(e).isNotEmpty &&
        apiValueOf(e).toLowerCase() == raw.toLowerCase(),
    orElse: () => fallback,
  );
}

/// نوع السداد (المسافة بين كل قسط والتاني).
enum PaymentFrequency {
  monthly('Monthly', 'enums.frequency.monthly', 1),
  bimonthly('Bimonthly', 'enums.frequency.bimonthly', 2),
  quarterly('Quarterly', 'enums.frequency.quarterly', 3),
  semiAnnual('SemiAnnual', 'enums.frequency.semi_annual', 6),
  annual('Annual', 'enums.frequency.annual', 12),
  unknown('', 'enums.unknown', 1);

  const PaymentFrequency(this.apiValue, this._key, this.months);

  final String apiValue;
  final String _key;

  /// عدد الشهور بين كل قسط واللي بعده.
  final int months;

  String get label => _key.tr();

  /// الاختيارات اللي بتظهر في الفورم.
  static const List<PaymentFrequency> selectable = [
    monthly,
    bimonthly,
    quarterly,
    semiAnnual,
    annual,
  ];

  static PaymentFrequency fromApi(dynamic value) =>
      _fromApi(values, value, (e) => e.apiValue, PaymentFrequency.unknown);
}

/// نوع الدفع: كاش أو آجل.
enum PaymentType {
  cash('Cash', 'enums.payment_type.cash'),
  deferred('Deferred', 'enums.payment_type.deferred'),
  unknown('', 'enums.unknown');

  const PaymentType(this.apiValue, this._key);

  final String apiValue;
  final String _key;

  String get label => _key.tr();

  bool get isCash => this == PaymentType.cash;

  /// القيمة الرقمية في endpoints العقد المباشر: `1` = آجل، `2` = كاش.
  int get apiCode => isCash ? 2 : 1;

  /// بتقبل الاسم (`Cash` / `Deferred` / `Installment`) أو الرقم (`1` / `2`).
  static PaymentType fromApi(dynamic value) {
    final raw = value?.toString().trim().toLowerCase();
    if (raw == '1' || raw == 'installment') return PaymentType.deferred;
    if (raw == '2') return PaymentType.cash;
    return _fromApi(values, value, (e) => e.apiValue, PaymentType.unknown);
  }
}

/// حالة العقد.
enum ContractStatus {
  active('Active', 'enums.contract_status.active'),

  /// اتسدد بالكامل، أو عقد كاش اتدفع كله.
  completed('Completed', 'enums.contract_status.completed'),
  cancelled('Cancelled', 'enums.contract_status.cancelled'),
  unknown('', 'enums.unknown');

  const ContractStatus(this.apiValue, this._key);

  final String apiValue;
  final String _key;

  String get label => _key.tr();

  /// الحالات اللي بتظهر في فلتر ليستة المبيعات.
  static const List<ContractStatus> filterable = [active, completed, cancelled];

  static ContractStatus fromApi(dynamic value) =>
      _fromApi(values, value, (e) => e.apiValue, ContractStatus.unknown);
}

/// حالة القسط في جدول الأقساط.
enum InstallmentStatus {
  paid('Paid', 'enums.installment_status.paid'),

  /// `Late` في الـ API.
  overdue('Late', 'enums.installment_status.late'),
  partial('Partial', 'enums.installment_status.partial'),
  upcoming('Upcoming', 'enums.installment_status.upcoming'),
  unknown('', 'enums.unknown');

  const InstallmentStatus(this.apiValue, this._key);

  final String apiValue;
  final String _key;

  String get label => _key.tr();

  static InstallmentStatus fromApi(dynamic value) =>
      _fromApi(values, value, (e) => e.apiValue, InstallmentStatus.unknown);
}

/// نوع سند القبض في العقد: مقدم أو تحصيل قسط.
enum ContractPaymentKind {
  downPayment('DownPayment', 'enums.payment_kind.down_payment'),
  installment('Installment', 'enums.payment_kind.installment'),
  unknown('', 'enums.unknown');

  const ContractPaymentKind(this.apiValue, this._key);

  final String apiValue;
  final String _key;

  String get label => _key.tr();

  static ContractPaymentKind fromApi(dynamic value) =>
      _fromApi(values, value, (e) => e.apiValue, ContractPaymentKind.unknown);
}

/// طريقة الدفع في طلب العميل (الطلب كله أو صنف واحد).
enum OrderPaymentMethod {
  cash('Cash', 'enums.order_payment_method.cash'),
  installment('Installment', 'enums.order_payment_method.installment'),

  /// الطلب فيه أصناف كاش وأصناف تقسيط.
  mixed('Mixed', 'enums.order_payment_method.mixed'),
  unknown('', 'enums.unknown');

  const OrderPaymentMethod(this.apiValue, this._key);

  final String apiValue;
  final String _key;

  String get label => _key.tr();

  static OrderPaymentMethod fromApi(dynamic value) =>
      _fromApi(values, value, (e) => e.apiValue, OrderPaymentMethod.unknown);
}

/// حالة طلب العميل.
///
/// الـ API بيرجعها نص من غير enum في الـ swagger. الطلب بيبدأ `Pending`،
/// والرفض بيخليه `Rejected`، والتحويل لعقد بيخليه حالة تالتة — فأي قيمة
/// غير الاتنين دول بتتحسب "مقبول".
enum ClientOrderStatus {
  pending('Pending', 'enums.order_status.pending'),
  accepted('', 'enums.order_status.accepted'),
  rejected('Rejected', 'enums.order_status.rejected');

  const ClientOrderStatus(this.apiValue, this._key);

  final String apiValue;
  final String _key;

  String get label => _key.tr();

  static ClientOrderStatus fromApi(dynamic value) {
    final raw = value?.toString().trim().toLowerCase() ?? '';
    if (raw.isEmpty || raw == 'pending') return ClientOrderStatus.pending;
    if (raw == 'rejected') return ClientOrderStatus.rejected;
    return ClientOrderStatus.accepted;
  }
}

/// نوع الخزنة.
enum TreasuryType {
  main('Main', 'enums.treasury_type.main'),
  subRepresentative('SubRepresentative', 'enums.treasury_type.representative'),
  bank('Bank', 'enums.treasury_type.bank'),
  profits('Profits', 'enums.treasury_type.profits'),
  subRepresentativeProfits(
    'SubRepresentativeProfits',
    'enums.treasury_type.representative_profits',
  ),
  companyProfits('CompanyProfits', 'enums.treasury_type.company_profits'),
  unknown('', 'enums.unknown');

  const TreasuryType(this.apiValue, this._key);

  final String apiValue;
  final String _key;

  String get label => _key.tr();

  static TreasuryType fromApi(dynamic value) =>
      _fromApi(values, value, (e) => e.apiValue, TreasuryType.unknown);

  /// الأنواع اللي ينفع تتختار في فورم الخزنة. خزن الأرباح افتراضية
  /// (مفيهاش فلوس حقيقية) ومتتعرضش أبداً كخيار.
  static const List<TreasuryType> selectable = [main, subRepresentative, bank];

  /// خزنة أرباح افتراضية (مش بتظهر في `treasuries` ولا الـ lookup).
  bool get isProfits =>
      this == profits ||
      this == subRepresentativeProfits ||
      this == companyProfits;
}

/// نوع السند/الحركة: قبض (فلوس داخلة) أو صرف (فلوس خارجة).
enum VoucherType {
  receipt('Receipt', 'enums.voucher_type.receipt'),
  payment('Payment', 'enums.voucher_type.payment'),
  unknown('', 'enums.unknown');

  const VoucherType(this.apiValue, this._key);

  final String apiValue;
  final String _key;

  String get label => _key.tr();

  bool get isReceipt => this == receipt;

  static VoucherType fromApi(dynamic value) =>
      _fromApi(values, value, (e) => e.apiValue, VoucherType.unknown);
}

/// مصدر حركة الخزنة أو السند (`referenceType`).
///
/// معنى `referenceId` بيتغير حسب النوع: id المصروف/الإيراد، أو العقد
/// ([isContract])، أو التحويل، أو السند نفسه ([other]).
enum TreasuryReferenceType {
  installment('Installment', 'installment'),
  supplierPayment('SupplierPayment', 'supplier_payment'),
  expense('Expense', 'expense'),
  contractDownPayment('ContractDownPayment', 'contract_down_payment'),
  transferIn('TransferIn', 'transfer_in'),
  transferOut('TransferOut', 'transfer_out'),
  other('Other', 'other'),
  contract('Contract', 'contract'),
  supplierPurchase('SupplierPurchase', 'supplier_purchase'),
  clientOrder('ClientOrder', 'client_order'),
  representativeCommission('RepresentativeCommission', 'commission_payout'),
  representativeCommissionPayout(
    'RepresentativeCommissionPayout',
    'commission_payout',
  ),
  shareholderCapital('ShareholderCapital', 'shareholder_capital'),
  shareholderCapitalAdjustment(
    'ShareholderCapitalAdjustment',
    'shareholder_capital',
  ),
  profitDistribution('ProfitDistribution', 'profit_distribution'),
  profitAccrual('ProfitAccrual', 'profit_accrual'),
  shareholderProfitCapitalization(
    'ShareholderProfitCapitalization',
    'profit_capitalization',
  ),
  subAccountTransfer('SubAccountTransfer', 'sub_account'),
  contractReturn('ContractReturn', 'contract_return'),
  revenue('Revenue', 'revenue'),
  revenueRepresentativeCommission(
    'RevenueRepresentativeCommission',
    'revenue_commission',
  ),
  expenseRepresentativeCommission(
    'ExpenseRepresentativeCommission',
    'expense_commission',
  ),
  companyCapitalAdjustment('CompanyCapitalAdjustment', 'company_account'),
  companyProfitShare('CompanyProfitShare', 'company_profit_share'),
  unknown('', 'unknown');

  const TreasuryReferenceType(this.apiValue, this._key);

  final String apiValue;
  final String _key;

  String get label => 'enums.reference_type.$_key'.tr();

  /// `referenceId` = id العقد → زرار "فتح العقد".
  bool get isContract =>
      this == installment ||
      this == contractDownPayment ||
      this == contract ||
      this == contractReturn;

  bool get isTransfer => this == transferIn || this == transferOut;

  static TreasuryReferenceType fromApi(dynamic value) => _fromApi(
        values,
        value,
        (e) => e.apiValue,
        TreasuryReferenceType.unknown,
      );
}

/// نوع الطرف في الحركة أو السند (`partyType` / `relatedPartyType`).
enum TreasuryPartyType {
  customer('Customer', 'customer'),
  supplier('Supplier', 'supplier'),
  shareholder('Shareholder', 'shareholder'),
  representative('Representative', 'representative'),
  subAccount('SubAccount', 'sub_account'),
  treasury('Treasury', 'treasury'),
  company('Company', 'company'),
  expense('Expense', 'expense'),
  revenue('Revenue', 'revenue'),
  commissionPayout('CommissionPayout', 'commission_payout'),

  /// سند مجمّع (ترحيل الأرباح لرأس المال).
  shareholders('Shareholders', 'shareholders'),
  other('Other', 'other'),
  unknown('', 'unknown');

  const TreasuryPartyType(this.apiValue, this._key);

  final String apiValue;
  final String _key;

  String get label => 'enums.party_type.$_key'.tr();

  /// الأطراف اللي ليها بحث في `vouchers/parties`.
  bool get isSearchable =>
      this == customer ||
      this == supplier ||
      this == shareholder ||
      this == subAccount ||
      this == representative;

  static TreasuryPartyType fromApi(dynamic value) =>
      _fromApi(values, value, (e) => e.apiValue, TreasuryPartyType.unknown);
}

/// حالة العميل بالنسبة للأقساط المتأخرة.
enum ClientStatus {
  newClient('New', 'enums.client_status.new'),
  onTrack('OnTrack', 'enums.client_status.on_track'),
  oneOverdue('OneOverdue', 'enums.client_status.one_overdue'),
  multipleOverdue('MultipleOverdue', 'enums.client_status.multiple_overdue'),
  unknown('', 'enums.unknown');

  const ClientStatus(this.apiValue, this._key);

  final String apiValue;
  final String _key;

  String get label => _key.tr();

  /// الحالات اللي محتاجة تنبيه بصري أحمر.
  bool get isOverdue =>
      this == ClientStatus.oneOverdue || this == ClientStatus.multipleOverdue;

  static ClientStatus fromApi(dynamic value) =>
      _fromApi(values, value, (e) => e.apiValue, ClientStatus.unknown);
}

/// تقييم العميل من A لـ D.
///
/// A = مفيش متأخر، B = قسط واحد، C = من 2 لـ 3، D = 4 أو أكتر.
/// `null` من الـ API معناها عميل ملهوش عقود → [ClientRating.none] ("جديد").
enum ClientRating {
  a('A', 'enums.rating.a'),
  b('B', 'enums.rating.b'),
  c('C', 'enums.rating.c'),
  d('D', 'enums.rating.d'),

  /// عميل ملهوش عقود — بيتعرض "جديد".
  none('', 'enums.rating.none');

  const ClientRating(this.apiValue, this._key);

  final String apiValue;
  final String _key;

  String get label => _key.tr();

  /// الحرف اللي بيتعرض جوه الـ badge، و"جديد" للعميل اللي ملهوش عقود.
  String get badgeText => this == ClientRating.none ? label : apiValue;

  static ClientRating fromApi(dynamic value) =>
      _fromApi(values, value, (e) => e.apiValue, ClientRating.none);
}
