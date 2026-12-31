import 'package:equatable/equatable.dart';

/// موقف عقد واحد في رسالة التذكير.
class ContractReminder extends Equatable {
  final int contractId;

  /// `null` لو العقد ملهوش منتجات باسم.
  final String? productNames;

  /// `null` = الإدارة.
  final int? representativeId;
  final String? representativeName;

  /// المبلغ المتأخر (أقساط فات ميعادها).
  final num overdue;

  /// كل المبلغ المتبقي في العقد، شامل المتأخر.
  final num remaining;

  const ContractReminder({
    required this.contractId,
    this.productNames,
    this.representativeId,
    this.representativeName,
    this.overdue = 0,
    this.remaining = 0,
  });

  @override
  List<Object?> get props => [
    contractId,
    productNames,
    representativeId,
    representativeName,
    overdue,
    remaining,
  ];
}

/// عقود العميل عند مندوب واحد (أو الإدارة).
class RepresentativeReminder extends Equatable {
  /// `null` = الإدارة.
  final int? representativeId;
  final String? representativeName;
  final List<ContractReminder> contracts;

  const RepresentativeReminder({
    this.representativeId,
    this.representativeName,
    this.contracts = const [],
  });

  num get overdue => contracts.fold<num>(0, (sum, c) => sum + c.overdue);

  num get remaining => contracts.fold<num>(0, (sum, c) => sum + c.remaining);

  List<ContractReminder> get overdueContracts =>
      contracts.where((c) => c.overdue > 0).toList();

  @override
  List<Object?> get props => [representativeId, representativeName, contracts];
}

/// بيانات التذكير لعميل: رقمه، وعقوده النشطة مجمّعة بالمندوب.
class ClientReminders extends Equatable {
  final String clientName;

  /// رقم الواتساب لو موجود، وإلا التليفون.
  final String phone;
  final List<RepresentativeReminder> groups;

  const ClientReminders({
    this.clientName = '',
    this.phone = '',
    this.groups = const [],
  });

  /// بتجمّع [contracts] بالمندوب بنفس ترتيب ظهورهم. الرقم 0 = الإدارة.
  factory ClientReminders.group({
    required String clientName,
    required String phone,
    required List<ContractReminder> contracts,
  }) {
    final byRepresentative = <int, List<ContractReminder>>{};
    for (final contract in contracts) {
      byRepresentative
          .putIfAbsent(contract.representativeId ?? 0, () => [])
          .add(contract);
    }
    return ClientReminders(
      clientName: clientName,
      phone: phone,
      groups: [
        for (final MapEntry(:key, :value) in byRepresentative.entries)
          RepresentativeReminder(
            representativeId: key == 0 ? null : key,
            representativeName: key == 0
                ? null
                : value.first.representativeName,
            contracts: value,
          ),
      ],
    );
  }

  @override
  List<Object?> get props => [clientName, phone, groups];
}
