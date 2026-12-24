import 'package:equatable/equatable.dart';

import '../../../../../../core/enum/app_enums.dart';
import '../../../../../../core/extensions/extensions.dart';
import '../../../../../../core/helpers/helpers.dart';
import '../../../../../../core/params/params.dart';

/// باراميترات ليستة طلبات العملاء.
class ClientOrdersParams extends Equatable {
  final PageParams page;

  /// بحث بالاسم أو التليفون — لو كله أرقام بيتبعت كـ `phone`.
  final String search;

  const ClientOrdersParams({
    this.page = const PageParams(),
    this.search = '',
  });

  Map<String, dynamic> toQuery() {
    final term = search.trim().toEnglishDigits;
    final isPhone = term.isNotEmpty && RegExp(r'^[0-9+\s]+$').hasMatch(term);

    return {
      ...page.toJson(),
      if (term.isNotEmpty) isPhone ? 'phone' : 'name': term,
    };
  }

  ClientOrdersParams copyWith({PageParams? page, String? search}) =>
      ClientOrdersParams(
        page: page ?? this.page,
        search: search ?? this.search,
      );

  @override
  List<Object?> get props => [page, search];
}

/// صنف في طلب العميل — كل صنف ليه طريقة دفع لوحده.
class ClientOrderItem extends Equatable {
  final int? productId;
  final String productName;
  final num quantity;
  final num price;
  final num lineTotal;
  final OrderPaymentMethod paymentMethod;

  // ─── التقسيط بس ──────────────────────────────────────────────
  final int? installmentMonths;
  final num? downPayment;
  final num? monthlyInstallment;

  const ClientOrderItem({
    this.productId,
    this.productName = '',
    this.quantity = 1,
    this.price = 0,
    this.lineTotal = 0,
    this.paymentMethod = OrderPaymentMethod.unknown,
    this.installmentMonths,
    this.downPayment,
    this.monthlyInstallment,
  });

  factory ClientOrderItem.fromJson(Map<String, dynamic> json) =>
      ClientOrderItem(
        productId: AppJson.toInt(json['productId']),
        productName: AppJson.string(json['productName']) ?? '',
        quantity: AppJson.toNum(json['quantity']) ?? 1,
        price: AppJson.toNum(json['price']) ?? 0,
        lineTotal: AppJson.toNum(json['lineTotal']) ?? 0,
        paymentMethod: OrderPaymentMethod.fromApi(json['paymentMethod']),
        installmentMonths: AppJson.toInt(json['installmentMonths']),
        downPayment: AppJson.toNum(json['downPayment']),
        monthlyInstallment: AppJson.toNum(json['monthlyInstallment']),
      );

  bool get isInstallment => paymentMethod == OrderPaymentMethod.installment;

  @override
  List<Object?> get props => [
        productId,
        productName,
        quantity,
        price,
        lineTotal,
        paymentMethod,
        installmentMonths,
        downPayment,
        monthlyInstallment,
      ];
}

/// طلب من تطبيق العملاء.
class ClientOrder extends Equatable {
  final int id;
  final String clientName;
  final String clientPhone;
  final DateTime? orderDate;
  final OrderPaymentMethod paymentMethod;
  final num totalAmount;
  final num downPayment;
  final int installmentsCount;
  final num installmentAmount;
  final ClientOrderStatus status;
  final String? notes;
  final String? deliveryAddress;
  final DateTime? preferredDeliveryDate;
  final List<ClientOrderItem> items;

  const ClientOrder({
    required this.id,
    this.clientName = '',
    this.clientPhone = '',
    this.orderDate,
    this.paymentMethod = OrderPaymentMethod.unknown,
    this.totalAmount = 0,
    this.downPayment = 0,
    this.installmentsCount = 0,
    this.installmentAmount = 0,
    this.status = ClientOrderStatus.pending,
    this.notes,
    this.deliveryAddress,
    this.preferredDeliveryDate,
    this.items = const [],
  });

  factory ClientOrder.fromJson(Map<String, dynamic> json) => ClientOrder(
        id: AppJson.toInt(json['id']) ?? 0,
        clientName: AppJson.string(json['clientName']) ?? '',
        clientPhone: AppJson.string(json['clientPhone']) ?? '',
        orderDate: AppFormat.parseDate(json['orderDate']),
        paymentMethod: OrderPaymentMethod.fromApi(json['paymentMethod']),
        totalAmount: AppJson.toNum(json['totalAmount']) ?? 0,
        downPayment: AppJson.toNum(json['downPayment']) ?? 0,
        installmentsCount: AppJson.toInt(json['installmentsCount']) ?? 0,
        installmentAmount: AppJson.toNum(json['installmentAmount']) ?? 0,
        status: ClientOrderStatus.fromApi(json['status']),
        notes: AppJson.string(json['notes']),
        deliveryAddress: AppJson.string(json['deliveryAddress']),
        preferredDeliveryDate:
            AppFormat.parseDate(json['preferredDeliveryDate']),
        items: AppJson.list(json['items'], ClientOrderItem.fromJson),
      );

  bool get isPending => status == ClientOrderStatus.pending;

  /// فيه صنف بالتقسيط؟ ساعتها تاريخ أول قسط مطلوب في التحويل.
  bool get hasInstallmentItems =>
      items.any((item) => item.isInstallment) ||
      (items.isEmpty && paymentMethod != OrderPaymentMethod.cash);

  /// عدد القطع في الطلب.
  num get totalQuantity =>
      items.fold<num>(0, (sum, item) => sum + item.quantity);

  ClientOrder copyWith({ClientOrderStatus? status}) => ClientOrder(
        id: id,
        clientName: clientName,
        clientPhone: clientPhone,
        orderDate: orderDate,
        paymentMethod: paymentMethod,
        totalAmount: totalAmount,
        downPayment: downPayment,
        installmentsCount: installmentsCount,
        installmentAmount: installmentAmount,
        status: status ?? this.status,
        notes: notes,
        deliveryAddress: deliveryAddress,
        preferredDeliveryDate: preferredDeliveryDate,
        items: items,
      );

  @override
  List<Object?> get props => [
        id,
        clientName,
        clientPhone,
        orderDate,
        paymentMethod,
        totalAmount,
        downPayment,
        installmentsCount,
        installmentAmount,
        status,
        notes,
        deliveryAddress,
        preferredDeliveryDate,
        items,
      ];
}

/// جسم تحويل الطلب لعقد — التواريخ `DateOnly` (`yyyy-MM-dd`).
class ConvertOrderRequest extends Equatable {
  final int warehouseId;
  final int treasuryId;

  /// `0` = الإدارة.
  final int? representativeId;

  /// `null` = النسبة الافتراضية للمندوب.
  final num? representativeCommissionPercent;
  final DateTime dateOfSale;

  /// مطلوب لو الطلب فيه صنف بالتقسيط.
  final DateTime? firstInstallmentDate;
  final String? notes;

  const ConvertOrderRequest({
    required this.warehouseId,
    required this.treasuryId,
    this.representativeId,
    this.representativeCommissionPercent,
    required this.dateOfSale,
    this.firstInstallmentDate,
    this.notes,
  });

  Map<String, dynamic> toJson() => {
        'warehouseId': warehouseId,
        'treasuryId': treasuryId,
        'representativeId': ?representativeId,
        'representativeCommissionPercent': ?representativeCommissionPercent,
        'dateOfSale': AppFormat.apiDate(dateOfSale),
        if (firstInstallmentDate != null)
          'firstInstallmentDate': AppFormat.apiDate(firstInstallmentDate!),
        'notes': ?notes,
      };

  @override
  List<Object?> get props => [
        warehouseId,
        treasuryId,
        representativeId,
        representativeCommissionPercent,
        dateOfSale,
        firstInstallmentDate,
        notes,
      ];
}

/// نتيجة التحويل: عقد لكل صنف.
class ConvertOrderResult extends Equatable {
  final List<int> contractIds;

  const ConvertOrderResult({this.contractIds = const []});

  factory ConvertOrderResult.fromJson(Map<String, dynamic> json) {
    final raw = json['contractIds'];
    return ConvertOrderResult(
      contractIds: raw is List
          ? raw.map(AppJson.toInt).whereType<int>().toList()
          : const [],
    );
  }

  @override
  List<Object?> get props => [contractIds];
}
