import 'package:equatable/equatable.dart';

/// بيدوّر على عقود العميل اللي ينفع يتحصّل منها (نشطة وعليها باقي).
class FindCollectableContractsEvent extends Equatable {
  final int clientId;

  const FindCollectableContractsEvent(this.clientId);

  @override
  List<Object?> get props => [clientId];
}
