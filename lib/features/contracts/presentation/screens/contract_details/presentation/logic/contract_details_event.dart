import 'package:equatable/equatable.dart';

import '../../../../../models/contract_change.dart';

sealed class ContractDetailsEvent extends Equatable {
  const ContractDetailsEvent();

  @override
  List<Object?> get props => [];
}

/// بتحمّل تفاصيل العقد.
class LoadContractDetailsEvent extends ContractDetailsEvent {
  final int id;

  /// `true` في السحب للتحديث أو بعد أكشن: البيانات الحالية تفضل ظاهرة.
  final bool silent;

  const LoadContractDetailsEvent(this.id, {this.silent = false});

  @override
  List<Object?> get props => [id, silent];
}

/// تغيير حصل على العقد ده في شاشة تانية أو من أكشن.
class ContractDetailsChangedEvent extends ContractDetailsEvent {
  final ContractChange change;

  const ContractDetailsChangedEvent(this.change);

  @override
  List<Object?> get props => [change];
}
