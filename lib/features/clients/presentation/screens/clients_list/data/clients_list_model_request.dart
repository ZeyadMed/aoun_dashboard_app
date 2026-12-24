import 'package:equatable/equatable.dart';

import '../../../../../../core/enum/app_enums.dart';
import '../../../../../../core/helpers/helpers.dart';
import '../../../../../../core/params/params.dart';

/// باراميترات البحث والفلترة في ليستة العملاء.
class ClientsListParams extends Equatable {
  final PageParams page;

  /// بحث بالاسم أو رقم التليفون أو كود العميل.
  final String search;

  /// العملاء اللي عندهم أقساط متأخرة بس.
  final bool onlyOverdue;

  /// لو `false` بيخفي العملاء اللي كل عقودهم كاش (عملاء مبيعات مش تقسيط).
  /// العملاء اللي ملهمش عقود بيظهروا عادي في الحالتين.
  /// خليها `false` في شاشة عملاء التقسيط.
  final bool includeCashOnly;

  const ClientsListParams({
    this.page = const PageParams(),
    this.search = '',
    this.onlyOverdue = false,
    this.includeCashOnly = false,
  });

  Map<String, dynamic> toQuery() => {
        ...page.toJson(),
        if (search.trim().isNotEmpty) 'search': search.trim(),
        'onlyOverdue': onlyOverdue,
        'includeCashOnly': includeCashOnly,
      };

  ClientsListParams copyWith({
    PageParams? page,
    String? search,
    bool? onlyOverdue,
    bool? includeCashOnly,
  }) =>
      ClientsListParams(
        page: page ?? this.page,
        search: search ?? this.search,
        onlyOverdue: onlyOverdue ?? this.onlyOverdue,
        includeCashOnly: includeCashOnly ?? this.includeCashOnly,
      );

  @override
  List<Object?> get props => [page, search, onlyOverdue, includeCashOnly];
}

/// عنصر واحد في ليستة العملاء.
class ClientListItem extends Equatable {
  final int id;
  final String fullName;
  final String phoneNumber;
  final String address;
  final bool isActive;
  final String? imageUrl;

  /// أسماء كل المنتجات اللي العميل اشتراها، مفصولة بـ "، ".
  final String? goods;

  /// "عدد الأقساط المدفوعة / إجمالي الأقساط" على كل عقوده.
  final String? installmentProgress;

  /// قيمة القسط في العقد الرئيسي (آخر عقد نشط).
  final num? installmentAmount;
  final PaymentFrequency paymentFrequency;

  /// إجمالي قيمة كل عقوده (المقدم + الأقساط).
  final num totalContractAmount;
  final num remainingAmount;

  final int overdueInstallmentsCount;
  final num overdueInstallmentsAmount;
  final DateTime? oldestOverdueDueDate;

  /// عدد أيام التأخير من أقدم قسط متأخر لحد النهارده.
  final int maxDelayDays;

  final ClientRating rating;
  final ClientStatus status;

  const ClientListItem({
    required this.id,
    required this.fullName,
    this.phoneNumber = '',
    this.address = '',
    this.isActive = true,
    this.imageUrl,
    this.goods,
    this.installmentProgress,
    this.installmentAmount,
    this.paymentFrequency = PaymentFrequency.unknown,
    this.totalContractAmount = 0,
    this.remainingAmount = 0,
    this.overdueInstallmentsCount = 0,
    this.overdueInstallmentsAmount = 0,
    this.oldestOverdueDueDate,
    this.maxDelayDays = 0,
    this.rating = ClientRating.none,
    this.status = ClientStatus.unknown,
  });

  factory ClientListItem.fromJson(Map<String, dynamic> json) => ClientListItem(
        id: _toInt(json['id']) ?? 0,
        fullName: json['fullName']?.toString() ?? '',
        phoneNumber: json['phoneNumber']?.toString() ?? '',
        address: json['address']?.toString() ?? '',
        isActive: json['isActive'] as bool? ?? true,
        imageUrl: _nullIfEmpty(json['imageUrl']),
        goods: _nullIfEmpty(json['goods']),
        installmentProgress: _nullIfEmpty(json['installmentProgress']),
        installmentAmount: _toNum(json['installmentAmount']),
        paymentFrequency: PaymentFrequency.fromApi(json['paymentFrequency']),
        totalContractAmount: _toNum(json['totalContractAmount']) ?? 0,
        remainingAmount: _toNum(json['remainingAmount']) ?? 0,
        overdueInstallmentsCount: _toInt(json['overdueInstallmentsCount']) ?? 0,
        overdueInstallmentsAmount:
            _toNum(json['overdueInstallmentsAmount']) ?? 0,
        oldestOverdueDueDate: AppFormat.parseDate(json['oldestOverdueDueDate']),
        maxDelayDays: _toInt(json['maxDelayDays']) ?? 0,
        rating: ClientRating.fromApi(json['rating']),
        status: ClientStatus.fromApi(json['status']),
      );

  /// عنده أقساط متأخرة؟
  bool get hasOverdue => overdueInstallmentsCount > 0;

  /// نسبة التقدّم في السداد من [installmentProgress] ("4/12" → 0.33).
  ///
  /// بترجع `null` لو العميل ملهوش عقود أو الصيغة مش مفهومة.
  double? get progress {
    final raw = installmentProgress;
    if (raw == null) return null;

    final parts = raw.split('/');
    if (parts.length != 2) return null;

    final paid = int.tryParse(parts.first.trim());
    final total = int.tryParse(parts.last.trim());
    if (paid == null || total == null || total <= 0) return null;

    return (paid / total).clamp(0.0, 1.0);
  }

  /// بتحدّث الحقول اللي ممكن تتغيّر من شاشة التعديل أو التفعيل،
  /// وبتسيب الأرقام المحسوبة على السيرفر زي ما هي.
  ClientListItem copyWith({
    String? fullName,
    String? phoneNumber,
    String? address,
    bool? isActive,
    String? imageUrl,
  }) =>
      ClientListItem(
        id: id,
        fullName: fullName ?? this.fullName,
        phoneNumber: phoneNumber ?? this.phoneNumber,
        address: address ?? this.address,
        isActive: isActive ?? this.isActive,
        imageUrl: imageUrl ?? this.imageUrl,
        goods: goods,
        installmentProgress: installmentProgress,
        installmentAmount: installmentAmount,
        paymentFrequency: paymentFrequency,
        totalContractAmount: totalContractAmount,
        remainingAmount: remainingAmount,
        overdueInstallmentsCount: overdueInstallmentsCount,
        overdueInstallmentsAmount: overdueInstallmentsAmount,
        oldestOverdueDueDate: oldestOverdueDueDate,
        maxDelayDays: maxDelayDays,
        rating: rating,
        status: status,
      );

  @override
  List<Object?> get props => [
        id,
        fullName,
        phoneNumber,
        address,
        isActive,
        imageUrl,
        goods,
        installmentProgress,
        installmentAmount,
        paymentFrequency,
        totalContractAmount,
        remainingAmount,
        overdueInstallmentsCount,
        overdueInstallmentsAmount,
        oldestOverdueDueDate,
        maxDelayDays,
        rating,
        status,
      ];
}

/// رد ليستة العملاء: الصفحة + عدّاد المتأخرين الكلي.
class ClientsListResponse extends Equatable {
  /// إجمالي عدد العملاء المتأخرين بغض النظر عن البحث — بيتعرض على Chip الفلتر.
  final int overdueClientsCount;
  final PaginatedResponse<ClientListItem> clients;

  const ClientsListResponse({
    this.overdueClientsCount = 0,
    this.clients = const PaginatedResponse<ClientListItem>(),
  });

  factory ClientsListResponse.fromJson(Map<String, dynamic> json) =>
      ClientsListResponse(
        overdueClientsCount: _toInt(json['overdueClientsCount']) ?? 0,
        clients: PaginatedResponse<ClientListItem>.fromJson(
          json['clients'],
          ClientListItem.fromJson,
        ),
      );

  /// بتدمج صفحة جديدة على الموجود، وبتاخد أحدث عدّاد للمتأخرين.
  ClientsListResponse appended(ClientsListResponse next) => ClientsListResponse(
        overdueClientsCount: next.overdueClientsCount,
        clients: clients.appended(next.clients, keyOf: (c) => c.id),
      );

  ClientsListResponse copyWith({
    int? overdueClientsCount,
    PaginatedResponse<ClientListItem>? clients,
  }) =>
      ClientsListResponse(
        overdueClientsCount: overdueClientsCount ?? this.overdueClientsCount,
        clients: clients ?? this.clients,
      );

  @override
  List<Object?> get props => [overdueClientsCount, clients];
}

// ─── Parsing helpers ──────────────────────────────────────────

int? _toInt(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v.toString());
}

num? _toNum(dynamic v) {
  if (v == null) return null;
  if (v is num) return v;
  return num.tryParse(v.toString());
}

String? _nullIfEmpty(dynamic v) {
  final s = v?.toString().trim();
  return (s == null || s.isEmpty) ? null : s;
}
