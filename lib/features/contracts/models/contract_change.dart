import 'dart:async';

import 'package:equatable/equatable.dart';

/// تغيير حصل على عقد في شاشة تانية (الفورم، التفاصيل، أو طلبات العملاء).
///
/// ليستة المبيعات وتفاصيل العقد وشاشة العميل بيسمعوا للتغييرات دي
/// ويحدّثوا نفسهم، بغض النظر المستخدم رجع إزاي.
sealed class ContractChange extends Equatable {
  /// العميل صاحب العقد — `null` لو مش معروف (طلبات العملاء مثلاً).
  final int? clientId;

  const ContractChange({this.clientId});

  @override
  List<Object?> get props => [clientId];
}

/// اتعمل عقد جديد أو اتعدّل.
class ContractSaved extends ContractChange {
  final int id;
  final bool isEdit;

  const ContractSaved(this.id, {required this.isEdit, super.clientId});

  @override
  List<Object?> get props => [id, isEdit, clientId];
}

/// اتلغى عقد (البضاعة رجعت للمخزن والمقدم اترد).
class ContractCancelled extends ContractChange {
  final int id;

  const ContractCancelled(this.id, {super.clientId});

  @override
  List<Object?> get props => [id, clientId];
}

/// اتحذف عقد نهائياً.
class ContractDeleted extends ContractChange {
  final int id;

  const ContractDeleted(this.id, {super.clientId});

  @override
  List<Object?> get props => [id, clientId];
}

/// دفعات العقد اتغيّرت: تحصيل، تعديل دفعة، حذف دفعة، أو إلغاء دفعات قسط.
///
/// المبالغ والأقساط وحالة العقد (Active ↔ Completed) بتتحسب على السيرفر،
/// فاللي بيسمع لازم يحمّل من جديد.
class ContractPaymentsChanged extends ContractChange {
  final int id;

  const ContractPaymentsChanged(this.id, {super.clientId});

  @override
  List<Object?> get props => [id, clientId];
}

/// طلب عميل اتحوّل لعقد أو أكتر (عقد لكل صنف).
class ContractsCreatedFromOrder extends ContractChange {
  final int orderId;
  final List<int> contractIds;

  const ContractsCreatedFromOrder(this.orderId, this.contractIds);

  @override
  List<Object?> get props => [orderId, contractIds];
}

/// قناة بث التغييرات بين شاشات موديول العقود.
///
/// بتتسجّل `registerLazySingleton`. الـ blocs اللي بتعمل تغيير بتنادي
/// [notify]، واللي محتاجة تتحدّث بتسمع لـ [changes].
class ContractsChangeNotifier {
  final StreamController<ContractChange> _controller =
      StreamController<ContractChange>.broadcast();

  Stream<ContractChange> get changes => _controller.stream;

  void notify(ContractChange change) {
    if (!_controller.isClosed) _controller.add(change);
  }

  Future<void> dispose() => _controller.close();
}
