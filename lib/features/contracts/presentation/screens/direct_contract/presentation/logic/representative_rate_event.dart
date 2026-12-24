import 'package:equatable/equatable.dart';

/// النسبة الافتراضية للمندوب لما الأدمن يختاره.
class FetchRepresentativeRateEvent extends Equatable {
  final int representativeId;

  const FetchRepresentativeRateEvent(this.representativeId);

  @override
  List<Object?> get props => [representativeId];
}
