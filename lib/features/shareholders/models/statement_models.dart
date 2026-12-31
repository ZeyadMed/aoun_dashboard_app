import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';

import '../../../core/enum/app_enums.dart';
import '../../../core/helpers/helpers.dart';
import '../../../core/params/params.dart';
import '../../treasury/models/voucher_model.dart';
import 'shareholder_model.dart';

/// فترة كشف حساب: `fromDate` / `toDate` (الـ `toDate` بتشمل اليوم كله).
class StatementPeriod extends Equatable {
  final DateTime? from;
  final DateTime? to;

  const StatementPeriod({this.from, this.to});

  bool get isSet => from != null || to != null;

  Map<String, dynamic> toQuery() => {
    if (from != null) 'fromDate': AppFormat.apiDate(from!),
    if (to != null) 'toDate': AppFormat.apiDate(to!),
  };

  @override
  List<Object?> get props => [from, to];
}

// ─── كشف حساب مساهم ──────────────────────────────────────────

/// نوع الحركة في كشف المساهم أو كشف التصنيف (`transactionType`).
enum ShareholderEntryType {
  capitalDeposit('CapitalDeposit', 'deposit'),
  capitalWithdrawal('CapitalWithdrawal', 'withdrawal'),
  profitCapitalization('ProfitCapitalization', 'capitalization'),
  profitDistribution('ProfitDistribution', 'distribution'),
  unknown('', 'unknown');

  const ShareholderEntryType(this.apiValue, this._key);

  final String apiValue;
  final String _key;

  String get label => 'shareholders.entry_type.$_key'.tr();

  /// الأنواع اللي بتتعرض كـ Chips في فلتر كشف الحساب.
  static const List<ShareholderEntryType> filters = [
    capitalDeposit,
    capitalWithdrawal,
    profitCapitalization,
    profitDistribution,
  ];

  static ShareholderEntryType fromApi(dynamic value) {
    final raw = value?.toString().toLowerCase();
    return values.firstWhere(
      (e) => e.apiValue.toLowerCase() == raw,
      orElse: () => unknown,
    );
  }
}

/// فلاتر كشف المساهم. الإجماليات بتتأثر بالفترة بس.
class ShareholderStatementFilter extends Equatable {
  final StatementPeriod period;
  final ShareholderEntryType? type;
  final int? classificationId;

  const ShareholderStatementFilter({
    this.period = const StatementPeriod(),
    this.type,
    this.classificationId,
  });

  ShareholderStatementFilter copyWith({
    StatementPeriod? period,
    ShareholderEntryType? Function()? type,
    int? Function()? classificationId,
  }) => ShareholderStatementFilter(
    period: period ?? this.period,
    type: type != null ? type() : this.type,
    classificationId: classificationId != null
        ? classificationId()
        : this.classificationId,
  );

  Map<String, dynamic> toQuery() => {
    ...period.toQuery(),
    'transactionType': ?type?.apiValue,
    'classificationId': ?classificationId,
  };

  @override
  List<Object?> get props => [period, type, classificationId];
}

/// سطر في كشف المساهم.
///
/// ⚠️ [id] في [ShareholderEntryType.profitDistribution] = id التسوية، وفي
/// باقي الأنواع id السند — فالمفتاح [key] = النوع + الـ id.
class ShareholderStatementEntry extends Equatable {
  final int id;
  final String voucherNumber;
  final DateTime? date;
  final ShareholderEntryType type;
  final String typeAr;
  final num amount;

  /// في التسوية بس.
  final num? companyShare;
  final num? shareholderShare;

  /// بيرجع 0 في التسوية — بيتعرض "—" ([hasBalance]).
  final num capitalBalanceAfter;
  final String treasuryName;
  final int? classificationId;
  final String? classificationName;
  final String? notes;

  const ShareholderStatementEntry({
    required this.id,
    this.voucherNumber = '',
    this.date,
    this.type = ShareholderEntryType.unknown,
    this.typeAr = '',
    this.amount = 0,
    this.companyShare,
    this.shareholderShare,
    this.capitalBalanceAfter = 0,
    this.treasuryName = '',
    this.classificationId,
    this.classificationName,
    this.notes,
  });

  factory ShareholderStatementEntry.fromJson(Map<String, dynamic> json) =>
      ShareholderStatementEntry(
        id: AppJson.toInt(json['id']) ?? 0,
        voucherNumber: AppJson.string(json['voucherNumber']) ?? '',
        date: AppFormat.parseDate(json['date']),
        type: ShareholderEntryType.fromApi(json['transactionType']),
        typeAr: AppJson.string(json['transactionTypeAr']) ?? '',
        amount: AppJson.toNum(json['amount']) ?? 0,
        companyShare: AppJson.toNum(json['companyShare']),
        shareholderShare: AppJson.toNum(json['shareholderShare']),
        capitalBalanceAfter: AppJson.toNum(json['capitalBalanceAfter']) ?? 0,
        treasuryName: AppJson.string(json['treasuryName']) ?? '',
        classificationId: AppJson.toInt(json['capitalClassificationId']),
        classificationName: AppJson.string(json['capitalClassificationName']),
        notes: AppJson.string(json['notes']),
      );

  String get key => '${type.apiValue}-$id';

  bool get isSettlement => type == ShareholderEntryType.profitDistribution;

  bool get hasBalance => !isSettlement;

  /// الاسم العربي من السيرفر، ولو مش موجود الترجمة.
  String get typeLabel => typeAr.isNotEmpty ? typeAr : type.label;

  /// المبلغ اللي بيأثر على رأس المال بالإشارة (السحب بالسالب).
  num get signedAmount =>
      type == ShareholderEntryType.capitalWithdrawal ? -amount : amount;

  @override
  List<Object?> get props => [
    id,
    voucherNumber,
    date,
    type,
    typeAr,
    amount,
    companyShare,
    shareholderShare,
    capitalBalanceAfter,
    treasuryName,
    classificationId,
    classificationName,
    notes,
  ];
}

/// `GET shareholders/{id}/statement`.
class ShareholderStatement extends Equatable {
  final Shareholder shareholder;
  final num totalCapitalDeposited;
  final num totalCapitalWithdrawn;
  final num totalProfitCapitalized;
  final num totalProfitDistributed;
  final num netCapitalBalance;
  final num accruedProfit;
  final PaginatedResponse<ShareholderStatementEntry> entries;

  const ShareholderStatement({
    required this.shareholder,
    this.totalCapitalDeposited = 0,
    this.totalCapitalWithdrawn = 0,
    this.totalProfitCapitalized = 0,
    this.totalProfitDistributed = 0,
    this.netCapitalBalance = 0,
    this.accruedProfit = 0,
    this.entries = const PaginatedResponse(),
  });

  factory ShareholderStatement.fromJson(
    Map<String, dynamic> json,
  ) => ShareholderStatement(
    shareholder: Shareholder.fromJson(
      AppJson.map(json['shareholder']) ?? const {},
    ),
    totalCapitalDeposited: AppJson.toNum(json['totalCapitalDeposited']) ?? 0,
    totalCapitalWithdrawn: AppJson.toNum(json['totalCapitalWithdrawn']) ?? 0,
    totalProfitCapitalized: AppJson.toNum(json['totalProfitCapitalized']) ?? 0,
    totalProfitDistributed: AppJson.toNum(json['totalProfitDistributed']) ?? 0,
    netCapitalBalance: AppJson.toNum(json['netCapitalBalance']) ?? 0,
    accruedProfit: AppJson.toNum(json['accruedProfit']) ?? 0,
    entries: PaginatedResponse<ShareholderStatementEntry>.fromJson(
      json['entries'],
      ShareholderStatementEntry.fromJson,
    ),
  );

  ShareholderStatement copyWith({
    PaginatedResponse<ShareholderStatementEntry>? entries,
  }) => ShareholderStatement(
    shareholder: shareholder,
    totalCapitalDeposited: totalCapitalDeposited,
    totalCapitalWithdrawn: totalCapitalWithdrawn,
    totalProfitCapitalized: totalProfitCapitalized,
    totalProfitDistributed: totalProfitDistributed,
    netCapitalBalance: netCapitalBalance,
    accruedProfit: accruedProfit,
    entries: entries ?? this.entries,
  );

  @override
  List<Object?> get props => [
    shareholder,
    totalCapitalDeposited,
    totalCapitalWithdrawn,
    totalProfitCapitalized,
    totalProfitDistributed,
    netCapitalBalance,
    accruedProfit,
    entries,
  ];
}

// ─── كشف أرباح الشركة ────────────────────────────────────────

/// مصدر حركة في كشف الشركة (`source`) — بيتبعت `?source=` مع التعديل
/// والحذف.
enum CompanyEntrySource {
  voucher('Voucher'),

  /// تحويل قديم — التصنيف مش بيتحفظ عليه.
  transfer('Transfer'),

  /// نظام قديم، ومش بيتعدّل.
  profitShare('ProfitShare'),
  unknown('');

  const CompanyEntrySource(this.apiValue);

  final String apiValue;

  static CompanyEntrySource fromApi(dynamic value) {
    final raw = value?.toString().toLowerCase();
    return values.firstWhere(
      (e) => e.apiValue.toLowerCase() == raw,
      orElse: () => unknown,
    );
  }
}

/// حركة في كشف أرباح الشركة.
class CompanyStatementEntry extends Equatable {
  final int id;
  final CompanyEntrySource source;
  final DateTime? date;

  /// `Receipt` / `Payment`.
  final String voucherType;
  final num amount;
  final num balanceAfter;
  final TreasuryReferenceType referenceType;

  /// في التسوية: id التسوية.
  final int? referenceId;
  final int? shareholderId;
  final String shareholderName;
  final int? counterpartyTreasuryId;
  final String counterpartyTreasuryName;
  final String voucherNumber;
  final int? classificationId;
  final String? classificationName;

  /// لو `true` بتتعدّل وتتحذف (مع `?source=`).
  final bool isEditable;
  final String? notes;

  const CompanyStatementEntry({
    required this.id,
    this.source = CompanyEntrySource.unknown,
    this.date,
    this.voucherType = '',
    this.amount = 0,
    this.balanceAfter = 0,
    this.referenceType = TreasuryReferenceType.unknown,
    this.referenceId,
    this.shareholderId,
    this.shareholderName = '',
    this.counterpartyTreasuryId,
    this.counterpartyTreasuryName = '',
    this.voucherNumber = '',
    this.classificationId,
    this.classificationName,
    this.isEditable = false,
    this.notes,
  });

  factory CompanyStatementEntry.fromJson(Map<String, dynamic> json) =>
      CompanyStatementEntry(
        id: AppJson.toInt(json['id']) ?? 0,
        source: CompanyEntrySource.fromApi(json['source']),
        date: AppFormat.parseDate(json['date']),
        voucherType: AppJson.string(json['voucherType']) ?? '',
        amount: AppJson.toNum(json['amount']) ?? 0,
        balanceAfter: AppJson.toNum(json['balanceAfter']) ?? 0,
        referenceType: TreasuryReferenceType.fromApi(json['referenceType']),
        referenceId: AppJson.toInt(json['referenceId']),
        shareholderId: AppJson.toInt(json['shareholderId']),
        shareholderName: AppJson.string(json['shareholderName']) ?? '',
        counterpartyTreasuryId: AppJson.toInt(json['counterpartyTreasuryId']),
        counterpartyTreasuryName:
            AppJson.string(json['counterpartyTreasuryName']) ?? '',
        voucherNumber: AppJson.string(json['voucherNumber']) ?? '',
        classificationId: AppJson.toInt(json['capitalClassificationId']),
        classificationName: AppJson.string(json['capitalClassificationName']),
        isEditable: AppJson.toBool(json['isEditable']) ?? false,
        notes: AppJson.string(json['notes']),
      );

  /// بتزوّد رصيد الشركة؟ (`Payment` أو تحويل صادر بينقّصوه.)
  bool get isIncoming {
    if (voucherType.toLowerCase() == 'receipt') return true;
    if (voucherType.toLowerCase() == 'payment') return false;
    return referenceType != TreasuryReferenceType.transferOut;
  }

  num get signedAmount => isIncoming ? amount : -amount;

  CompanyEntryKind get kind => switch (referenceType) {
    TreasuryReferenceType.profitDistribution ||
    TreasuryReferenceType.companyProfitShare ||
    TreasuryReferenceType.profitAccrual ||
    TreasuryReferenceType.shareholderProfitCapitalization =>
      CompanyEntryKind.profit,
    _ => isIncoming ? CompanyEntryKind.deposit : CompanyEntryKind.withdrawal,
  };

  /// التسوية بتفتح تفاصيلها.
  int? get settlementId =>
      referenceType == TreasuryReferenceType.profitDistribution
      ? referenceId
      : null;

  @override
  List<Object?> get props => [
    id,
    source,
    date,
    voucherType,
    amount,
    balanceAfter,
    referenceType,
    referenceId,
    shareholderId,
    shareholderName,
    counterpartyTreasuryId,
    counterpartyTreasuryName,
    voucherNumber,
    classificationId,
    classificationName,
    isEditable,
    notes,
  ];
}

/// تصنيف حركات كشف الشركة في الفلتر. حركات الأرباح (نصيب الشركة، التسويات،
/// الرسملة) لوحدها، وأي حركة تانية إيداع أو سحب حسب اتجاهها.
enum CompanyEntryKind {
  deposit('Deposit', 'shareholders.company_kind.deposit'),
  withdrawal('Withdrawal', 'shareholders.company_kind.withdrawal'),
  profit('Profit', 'shareholders.company_kind.profit');

  const CompanyEntryKind(this.apiValue, this._key);

  final String apiValue;
  final String _key;

  String get label => _key.tr();
}

/// فلتر كشف الشركة. [kind] = `null` → كل الحركات.
class CompanyStatementFilter extends Equatable {
  final StatementPeriod period;
  final CompanyEntryKind? kind;

  const CompanyStatementFilter({
    this.period = const StatementPeriod(),
    this.kind,
  });

  Map<String, dynamic> toQuery() => {
    ...period.toQuery(),
    'transactionType': ?kind?.apiValue,
  };

  CompanyStatementFilter withPeriod(StatementPeriod period) =>
      CompanyStatementFilter(period: period, kind: kind);

  CompanyStatementFilter withKind(CompanyEntryKind? kind) =>
      CompanyStatementFilter(period: period, kind: kind);

  @override
  List<Object?> get props => [period, kind];
}

/// `GET company-profit-statement`.
class CompanyStatement extends Equatable {
  /// ربح الشركة المعلّق — لسه مدخلش في الرصيد.
  final num pendingProfit;
  final num totalReceived;
  final num totalPaid;
  final num netBalance;
  final num currentBalance;

  /// المفروض يبقى 0 — لو لأ بيظهر تحذير صغير.
  final num unexplainedDifference;

  /// إجمالي كل نوع في الفترة كلها — مش بيتأثروا بفلتر النوع.
  final num totalDeposits;
  final num totalWithdrawals;
  final num totalProfit;
  final PaginatedResponse<CompanyStatementEntry> entries;

  const CompanyStatement({
    this.pendingProfit = 0,
    this.totalReceived = 0,
    this.totalPaid = 0,
    this.netBalance = 0,
    this.currentBalance = 0,
    this.unexplainedDifference = 0,
    this.totalDeposits = 0,
    this.totalWithdrawals = 0,
    this.totalProfit = 0,
    this.entries = const PaginatedResponse(),
  });

  factory CompanyStatement.fromJson(Map<String, dynamic> json) =>
      CompanyStatement(
        pendingProfit: AppJson.toNum(json['pendingProfit']) ?? 0,
        totalReceived: AppJson.toNum(json['totalReceived']) ?? 0,
        totalPaid: AppJson.toNum(json['totalPaid']) ?? 0,
        netBalance: AppJson.toNum(json['netBalance']) ?? 0,
        currentBalance: AppJson.toNum(json['currentBalance']) ?? 0,
        unexplainedDifference:
            AppJson.toNum(json['unexplainedDifference']) ?? 0,
        totalDeposits: AppJson.toNum(json['totalDeposits']) ?? 0,
        totalWithdrawals: AppJson.toNum(json['totalWithdrawals']) ?? 0,
        totalProfit: AppJson.toNum(json['totalProfit']) ?? 0,
        entries: PaginatedResponse<CompanyStatementEntry>.fromJson(
          json['entries'],
          CompanyStatementEntry.fromJson,
        ),
      );

  num totalOf(CompanyEntryKind kind) => switch (kind) {
    CompanyEntryKind.deposit => totalDeposits,
    CompanyEntryKind.withdrawal => totalWithdrawals,
    CompanyEntryKind.profit => totalProfit,
  };

  CompanyStatement copyWith({
    PaginatedResponse<CompanyStatementEntry>? entries,
  }) => CompanyStatement(
    pendingProfit: pendingProfit,
    totalReceived: totalReceived,
    totalPaid: totalPaid,
    netBalance: netBalance,
    currentBalance: currentBalance,
    unexplainedDifference: unexplainedDifference,
    totalDeposits: totalDeposits,
    totalWithdrawals: totalWithdrawals,
    totalProfit: totalProfit,
    entries: entries ?? this.entries,
  );

  @override
  List<Object?> get props => [
    pendingProfit,
    totalReceived,
    totalPaid,
    netBalance,
    currentBalance,
    unexplainedDifference,
    totalDeposits,
    totalWithdrawals,
    totalProfit,
    entries,
  ];
}

// ─── كشف حساب تصنيف ──────────────────────────────────────────

/// حركة في كشف التصنيف. الشركة بتظهر بـ `shareholderId = 0`.
class ClassificationStatementEntry extends Equatable {
  final int id;
  final String voucherNumber;
  final DateTime? date;
  final int? shareholderId;
  final String shareholderName;
  final ShareholderEntryType type;
  final String typeAr;
  final num amount;
  final num signedAmount;

  /// مش بيتأثر بفلتر التاريخ.
  final num runningBalance;
  final String treasuryName;
  final String? notes;

  const ClassificationStatementEntry({
    required this.id,
    this.voucherNumber = '',
    this.date,
    this.shareholderId,
    this.shareholderName = '',
    this.type = ShareholderEntryType.unknown,
    this.typeAr = '',
    this.amount = 0,
    this.signedAmount = 0,
    this.runningBalance = 0,
    this.treasuryName = '',
    this.notes,
  });

  factory ClassificationStatementEntry.fromJson(Map<String, dynamic> json) {
    final amount = AppJson.toNum(json['amount']) ?? 0;
    return ClassificationStatementEntry(
      id: AppJson.toInt(json['id']) ?? 0,
      voucherNumber: AppJson.string(json['voucherNumber']) ?? '',
      date: AppFormat.parseDate(json['date']),
      shareholderId: AppJson.toInt(json['shareholderId']),
      shareholderName: AppJson.string(json['shareholderName']) ?? '',
      type: ShareholderEntryType.fromApi(json['transactionType']),
      typeAr: AppJson.string(json['transactionTypeAr']) ?? '',
      amount: amount,
      signedAmount: AppJson.toNum(json['signedAmount']) ?? amount,
      runningBalance: AppJson.toNum(json['runningBalance']) ?? 0,
      treasuryName: AppJson.string(json['treasuryName']) ?? '',
      notes: AppJson.string(json['notes']),
    );
  }

  bool get isCompany => shareholderId == Shareholder.companyId;

  String get typeLabel => typeAr.isNotEmpty ? typeAr : type.label;

  @override
  List<Object?> get props => [
    id,
    voucherNumber,
    date,
    shareholderId,
    shareholderName,
    type,
    typeAr,
    amount,
    signedAmount,
    runningBalance,
    treasuryName,
    notes,
  ];
}

/// `GET capital-classifications/{id}/statement`. الإجماليات بتتأثر بالفترة.
class ClassificationStatement extends Equatable {
  final CapitalClassification classification;
  final num totalDeposits;
  final num totalWithdrawals;
  final num netBalance;
  final PaginatedResponse<ClassificationStatementEntry> entries;

  const ClassificationStatement({
    required this.classification,
    this.totalDeposits = 0,
    this.totalWithdrawals = 0,
    this.netBalance = 0,
    this.entries = const PaginatedResponse(),
  });

  factory ClassificationStatement.fromJson(Map<String, dynamic> json) =>
      ClassificationStatement(
        classification: CapitalClassification.fromJson(
          AppJson.map(json['classification']) ?? const {},
        ),
        totalDeposits: AppJson.toNum(json['totalDeposits']) ?? 0,
        totalWithdrawals: AppJson.toNum(json['totalWithdrawals']) ?? 0,
        netBalance: AppJson.toNum(json['netBalance']) ?? 0,
        entries: PaginatedResponse<ClassificationStatementEntry>.fromJson(
          json['entries'],
          ClassificationStatementEntry.fromJson,
        ),
      );

  ClassificationStatement copyWith({
    PaginatedResponse<ClassificationStatementEntry>? entries,
  }) => ClassificationStatement(
    classification: classification,
    totalDeposits: totalDeposits,
    totalWithdrawals: totalWithdrawals,
    netBalance: netBalance,
    entries: entries ?? this.entries,
  );

  @override
  List<Object?> get props => [
    classification,
    totalDeposits,
    totalWithdrawals,
    netBalance,
    entries,
  ];
}

/// Body إضافة تصنيف أو تعديله.
class ClassificationRequest extends Equatable {
  final String name;
  final String notes;

  const ClassificationRequest({required this.name, this.notes = ''});

  static const int nameMaxLength = 200;

  Map<String, dynamic> toJson() {
    final notes = this.notes.trim();
    return {'name': name.trim(), 'notes': notes.isEmpty ? null : notes};
  }

  @override
  List<Object?> get props => [name, notes];
}
