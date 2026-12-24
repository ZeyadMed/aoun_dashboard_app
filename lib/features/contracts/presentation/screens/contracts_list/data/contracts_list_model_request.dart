import 'package:equatable/equatable.dart';

import '../../../../../../core/enum/app_enums.dart';
import '../../../../../../core/helpers/helpers.dart';
import '../../../../../../core/params/params.dart';

/// فلاتر ليستة المبيعات (الـ BottomSheet).
///
/// كل حقل `null` معناه "الكل".
class ContractsFilter extends Equatable {
  /// قيمة [representativeId] اللي معناها "الإدارة".
  static const int managementRepresentativeId = 0;

  final PaymentType? paymentType;

  /// `true` = مباشر، `false` = من المخزن.
  final bool? isDirect;
  final ContractStatus? status;

  /// مندوب معيّن، و[managementRepresentativeId] (0) = الإدارة. للأدمن بس.
  final int? representativeId;

  /// اسم المندوب المختار — للعرض في الـ Chip بس، مش بيتبعت.
  final String? representativeName;

  /// فترة تاريخ البيع.
  final DateTime? fromDate;
  final DateTime? toDate;

  const ContractsFilter({
    this.paymentType,
    this.isDirect,
    this.status,
    this.representativeId,
    this.representativeName,
    this.fromDate,
    this.toDate,
  });

  bool get hasDateRange => fromDate != null && toDate != null;

  /// عدد الفلاتر المفعّلة (الفترة بتتحسب فلتر واحد).
  int get activeCount => [
        paymentType != null,
        isDirect != null,
        status != null,
        representativeId != null,
        hasDateRange,
      ].where((active) => active).length;

  bool get isEmpty => activeCount == 0;

  Map<String, dynamic> toQuery() => {
        'paymentType': ?paymentType?.apiValue,
        'isDirect': ?isDirect,
        'status': ?status?.apiValue,
        'representativeId': ?representativeId,
        if (hasDateRange) ...{
          'fromDate': AppFormat.apiDate(fromDate!),
          'toDate': AppFormat.apiDate(toDate!),
        },
      };

  // ─── شيل فلتر واحد (لما الـ Chip بتاعه يتقفل) ──────────────────

  ContractsFilter withoutPaymentType() => _copy(paymentType: null);
  ContractsFilter withoutSource() => _copy(isDirect: null);
  ContractsFilter withoutStatus() => _copy(status: null);
  ContractsFilter withoutRepresentative() =>
      _copy(representativeId: null, representativeName: null);
  ContractsFilter withoutDateRange() => _copy(fromDate: null, toDate: null);

  /// نسخة بكل الحقول المبعوتة صراحةً — `null` هنا معناها "شيل الفلتر".
  ContractsFilter _copy({
    Object? paymentType = _keep,
    Object? isDirect = _keep,
    Object? status = _keep,
    Object? representativeId = _keep,
    Object? representativeName = _keep,
    Object? fromDate = _keep,
    Object? toDate = _keep,
  }) =>
      ContractsFilter(
        paymentType: paymentType == _keep
            ? this.paymentType
            : paymentType as PaymentType?,
        isDirect: isDirect == _keep ? this.isDirect : isDirect as bool?,
        status: status == _keep ? this.status : status as ContractStatus?,
        representativeId: representativeId == _keep
            ? this.representativeId
            : representativeId as int?,
        representativeName: representativeName == _keep
            ? this.representativeName
            : representativeName as String?,
        fromDate: fromDate == _keep ? this.fromDate : fromDate as DateTime?,
        toDate: toDate == _keep ? this.toDate : toDate as DateTime?,
      );

  static const Object _keep = Object();

  @override
  List<Object?> get props => [
        paymentType,
        isDirect,
        status,
        representativeId,
        representativeName,
        fromDate,
        toDate,
      ];
}

/// باراميترات الليستة: الصفحة والبحث والفلاتر.
class ContractsListParams extends Equatable {
  final PageParams page;
  final String search;
  final ContractsFilter filter;

  const ContractsListParams({
    this.page = const PageParams(),
    this.search = '',
    this.filter = const ContractsFilter(),
  });

  Map<String, dynamic> toQuery() => {
        ...page.toJson(),
        if (search.trim().isNotEmpty) 'search': search.trim(),
        ...filter.toQuery(),
      };

  ContractsListParams copyWith({
    PageParams? page,
    String? search,
    ContractsFilter? filter,
  }) =>
      ContractsListParams(
        page: page ?? this.page,
        search: search ?? this.search,
        filter: filter ?? this.filter,
      );

  @override
  List<Object?> get props => [page, search, filter];
}

/// منتج جوه كارت العقد.
class ContractListProduct extends Equatable {
  final int? productId;
  final String productName;
  final num quantity;

  const ContractListProduct({
    this.productId,
    this.productName = '',
    this.quantity = 1,
  });

  factory ContractListProduct.fromJson(Map<String, dynamic> json) =>
      ContractListProduct(
        productId: AppJson.toInt(json['productId']),
        productName: AppJson.string(json['productName']) ?? '',
        quantity: AppJson.toNum(json['quantity']) ?? 1,
      );

  @override
  List<Object?> get props => [productId, productName, quantity];
}

/// عقد في ليستة المبيعات.
class ContractListItem extends Equatable {
  final int id;
  final int clientId;
  final String clientName;
  final String clientPhone;
  final PaymentType paymentType;
  final bool isDirectContract;
  final List<ContractListProduct> items;
  final DateTime? dateOfSale;

  /// `0` أو `null` = الإدارة.
  final int? representativeId;
  final String? representativeName;
  final num cashPrice;
  final num downPayment;
  final int installmentsCount;
  final num installmentAmount;
  final ContractStatus status;
  final String? notes;
  final DateTime? createdAt;
  final num totalContractAmount;
  final num totalPaid;
  final num remainingAmount;

  const ContractListItem({
    required this.id,
    this.clientId = 0,
    this.clientName = '',
    this.clientPhone = '',
    this.paymentType = PaymentType.unknown,
    this.isDirectContract = false,
    this.items = const [],
    this.dateOfSale,
    this.representativeId,
    this.representativeName,
    this.cashPrice = 0,
    this.downPayment = 0,
    this.installmentsCount = 0,
    this.installmentAmount = 0,
    this.status = ContractStatus.unknown,
    this.notes,
    this.createdAt,
    this.totalContractAmount = 0,
    this.totalPaid = 0,
    this.remainingAmount = 0,
  });

  factory ContractListItem.fromJson(Map<String, dynamic> json) =>
      ContractListItem(
        id: AppJson.toInt(json['id']) ?? 0,
        clientId: AppJson.toInt(json['clientId']) ?? 0,
        clientName: AppJson.string(json['clientName']) ?? '',
        clientPhone: AppJson.string(json['clientPhone']) ?? '',
        paymentType: PaymentType.fromApi(json['paymentType']),
        isDirectContract: AppJson.toBool(json['isDirectContract']) ?? false,
        items: AppJson.list(json['items'], ContractListProduct.fromJson),
        dateOfSale: AppFormat.parseDate(json['dateOfSale']),
        representativeId: AppJson.toInt(json['representativeId']),
        representativeName: AppJson.string(json['representativeName']),
        cashPrice: AppJson.toNum(json['cashPrice']) ?? 0,
        downPayment: AppJson.toNum(json['downPayment']) ?? 0,
        installmentsCount: AppJson.toInt(json['installmentsCount']) ?? 0,
        installmentAmount: AppJson.toNum(json['installmentAmount']) ?? 0,
        status: ContractStatus.fromApi(json['status']),
        notes: AppJson.string(json['notes']),
        createdAt: AppFormat.parseDate(json['createdAt']),
        totalContractAmount: AppJson.toNum(json['totalContractAmount']) ?? 0,
        totalPaid: AppJson.toNum(json['totalPaid']) ?? 0,
        remainingAmount: AppJson.toNum(json['remainingAmount']) ?? 0,
      );

  /// عقد الإدارة (ملهوش مندوب).
  bool get isManagement =>
      representativeId == null ||
      representativeId == ContractsFilter.managementRepresentativeId;

  /// أسماء المنتجات مفصولة بـ "، "، و`null` لو مفيش.
  String? get productNames {
    final names = items
        .map((e) => e.productName.trim())
        .where((name) => name.isNotEmpty)
        .toList();
    return names.isEmpty ? null : names.join('، ');
  }

  /// نسبة المدفوع من إجمالي العقد (0 → 1).
  double get paidRatio {
    if (totalContractAmount <= 0) return 0;
    return (totalPaid / totalContractAmount).clamp(0.0, 1.0).toDouble();
  }

  ContractListItem copyWith({ContractStatus? status}) => ContractListItem(
        id: id,
        clientId: clientId,
        clientName: clientName,
        clientPhone: clientPhone,
        paymentType: paymentType,
        isDirectContract: isDirectContract,
        items: items,
        dateOfSale: dateOfSale,
        representativeId: representativeId,
        representativeName: representativeName,
        cashPrice: cashPrice,
        downPayment: downPayment,
        installmentsCount: installmentsCount,
        installmentAmount: installmentAmount,
        status: status ?? this.status,
        notes: notes,
        createdAt: createdAt,
        totalContractAmount: totalContractAmount,
        totalPaid: totalPaid,
        remainingAmount: remainingAmount,
      );

  @override
  List<Object?> get props => [
        id,
        clientId,
        clientName,
        clientPhone,
        paymentType,
        isDirectContract,
        items,
        dateOfSale,
        representativeId,
        representativeName,
        cashPrice,
        downPayment,
        installmentsCount,
        installmentAmount,
        status,
        notes,
        createdAt,
        totalContractAmount,
        totalPaid,
        remainingAmount,
      ];
}
