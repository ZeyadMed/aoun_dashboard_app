import 'package:equatable/equatable.dart';

import '../../../core/helpers/helpers.dart';
import '../../../core/http/http.dart';
import '../../../core/params/params.dart';

/// المصروفات والإيرادات نفس الشكل بالظبط — الفرق في [FinanceKind].
enum FinanceKind {
  /// بينقص الخزنة، وسنده `PAY-EXP-`. `representativeCommission` = حصة
  /// بيتحملها المندوب.
  expense,

  /// بيزوّد الخزنة، وسنده `RCP-REV-`. `representativeCommission` = عمولة
  /// للمندوب.
  revenue;

  bool get isExpense => this == expense;

  String get listEndpoint =>
      isExpense ? Endpoints.expenses : Endpoints.revenues;

  String itemEndpoint(int id) =>
      isExpense ? Endpoints.expense(id) : Endpoints.revenue(id);

  /// مفتاح الترجمة تحت `finance.<expense|revenue>`.
  String key(String suffix) => 'finance.${name}_$suffix';
}

/// مصروف أو إيراد.
class FinanceEntry extends Equatable {
  final int id;

  /// `expenseNumber` أو `revenueNumber`.
  final String number;
  final num amount;

  /// `DateTime` من غير `Z` — بيتعرض التاريخ بس.
  final DateTime? date;
  final int treasuryId;
  final String treasuryName;
  final String? notes;
  final DateTime? createdAt;

  /// `null` = الإدارة.
  final int? representativeId;

  /// السيرفر بيرجع "الإدارة" لو [representativeId] = null.
  final String? representativeName;

  /// `amount × نسبة المندوب%`.
  final num representativeCommission;

  const FinanceEntry({
    required this.id,
    this.number = '',
    this.amount = 0,
    this.date,
    this.treasuryId = 0,
    this.treasuryName = '',
    this.notes,
    this.createdAt,
    this.representativeId,
    this.representativeName,
    this.representativeCommission = 0,
  });

  factory FinanceEntry.fromJson(Map<String, dynamic> json) => FinanceEntry(
    id: AppJson.toInt(json['id']) ?? 0,
    number:
        AppJson.string(json['expenseNumber'] ?? json['revenueNumber']) ?? '',
    amount: AppJson.toNum(json['amount']) ?? 0,
    date: AppFormat.parseDate(json['date']),
    treasuryId: AppJson.toInt(json['treasuryId']) ?? 0,
    treasuryName: AppJson.string(json['treasuryName']) ?? '',
    notes: AppJson.string(json['notes']),
    createdAt: AppFormat.parseDate(json['createdAt']),
    representativeId: AppJson.toInt(json['representativeId']),
    representativeName: AppJson.string(json['representativeName']),
    representativeCommission:
        AppJson.toNum(json['representativeCommission']) ?? 0,
  );

  @override
  List<Object?> get props => [
    id,
    number,
    amount,
    date,
    treasuryId,
    treasuryName,
    notes,
    createdAt,
    representativeId,
    representativeName,
    representativeCommission,
  ];
}

/// رد `GET expenses` / `GET revenues`: الإجمالي والصفحة.
class FinanceEntriesPage extends Equatable {
  /// ⚠️ إجمالي **كل** المصروفات/الإيرادات — مش بيتأثر بالفلاتر.
  final num total;
  final PaginatedResponse<FinanceEntry> items;

  const FinanceEntriesPage({
    this.total = 0,
    this.items = const PaginatedResponse(),
  });

  factory FinanceEntriesPage.fromJson(Map<String, dynamic> json) {
    final summary = AppJson.map(json['summary']) ?? const {};
    return FinanceEntriesPage(
      total:
          AppJson.toNum(summary['totalExpenses'] ?? summary['totalRevenues']) ??
          0,
      items: PaginatedResponse<FinanceEntry>.fromJson(
        json['items'],
        FinanceEntry.fromJson,
      ),
    );
  }

  @override
  List<Object?> get props => [total, items];
}

/// فلاتر المصروفات/الإيرادات.
class FinanceFilter extends Equatable {
  final int? treasuryId;

  /// `0` = الإدارة، و`null` = الكل. للأدمن بس.
  final int? representativeId;
  final DateTime? from;
  final DateTime? to;

  const FinanceFilter({
    this.treasuryId,
    this.representativeId,
    this.from,
    this.to,
  });

  bool get isEmpty =>
      treasuryId == null &&
      representativeId == null &&
      from == null &&
      to == null;

  Map<String, dynamic> toQuery() => {
    if (treasuryId != null) 'treasuryId': treasuryId,
    if (representativeId != null) 'representativeId': representativeId,
    if (from != null) 'from': AppFormat.apiDate(from!),
    if (to != null) 'to': AppFormat.apiDate(to!),
  };

  /// الـ `Function()` عشان القيمة تقدر تترجع `null`.
  FinanceFilter copyWith({
    int? Function()? treasuryId,
    int? Function()? representativeId,
    DateTime? Function()? from,
    DateTime? Function()? to,
  }) => FinanceFilter(
    treasuryId: treasuryId == null ? this.treasuryId : treasuryId(),
    representativeId: representativeId == null
        ? this.representativeId
        : representativeId(),
    from: from == null ? this.from : from(),
    to: to == null ? this.to : to(),
  );

  @override
  List<Object?> get props => [treasuryId, representativeId, from, to];
}

/// Body إضافة مصروف/إيراد أو تعديله.
class FinanceEntryRequest extends Equatable {
  /// أكبر من 0.
  final num amount;
  final DateTime date;

  /// مش خزنة أرباح.
  final int treasuryId;
  final String notes;

  /// `0` = الإدارة. في التعديل `null` = المندوب الحالي بيفضل. للمندوب
  /// بيتبعت `null` والسيرفر بيسجّل باسمه.
  final int? representativeId;

  const FinanceEntryRequest({
    required this.amount,
    required this.date,
    required this.treasuryId,
    this.notes = '',
    this.representativeId,
  });

  Map<String, dynamic> toJson() => {
    'amount': amount,
    'date': AppFormat.apiDate(date),
    'treasuryId': treasuryId,
    'notes': notes.trim(),
    if (representativeId != null) 'representativeId': representativeId,
  };

  @override
  List<Object?> get props => [
    amount,
    date,
    treasuryId,
    notes,
    representativeId,
  ];
}
