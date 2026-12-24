import 'package:equatable/equatable.dart';

/// بتحمّل كشف الحساب المختصر.
class LoadClientStatementEvent extends Equatable {
  final int clientId;

  /// `null` = السيرفر بيختار أحدث عقد.
  final int? contractId;

  const LoadClientStatementEvent(this.clientId, {this.contractId});

  @override
  List<Object?> get props => [clientId, contractId];
}
