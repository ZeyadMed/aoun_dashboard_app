import 'package:equatable/equatable.dart';

sealed class ClientContractsEvent extends Equatable {
  const ClientContractsEvent();

  @override
  List<Object?> get props => [];
}

/// بتحمّل أول صفحة من عقود العميل.
class LoadClientContractsEvent extends ClientContractsEvent {
  final int clientId;

  /// `false` في السحب للتحديث عشان العقود الحالية تفضل ظاهرة.
  final bool reset;

  const LoadClientContractsEvent(this.clientId, {this.reset = true});

  @override
  List<Object?> get props => [clientId, reset];
}

/// بتحمّل الصفحة اللي بعدها.
class LoadMoreClientContractsEvent extends ClientContractsEvent {
  const LoadMoreClientContractsEvent();
}

/// فلتر المندوب (للأدمن بس).
///
/// [representativeId]: `null` = الكل، `0` = عقود الإدارة.
class FilterContractsByRepresentativeEvent extends ClientContractsEvent {
  final int? representativeId;
  final String? representativeName;

  const FilterContractsByRepresentativeEvent({
    this.representativeId,
    this.representativeName,
  });

  @override
  List<Object?> get props => [representativeId, representativeName];
}
