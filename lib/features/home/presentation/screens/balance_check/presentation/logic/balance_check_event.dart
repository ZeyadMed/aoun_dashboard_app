import 'package:equatable/equatable.dart';

sealed class BalanceCheckEvent extends Equatable {
  const BalanceCheckEvent();

  @override
  List<Object?> get props => [];
}

class LoadBalanceCheckEvent extends BalanceCheckEvent {
  /// `false`: بيسيب البيانات ظاهرة لحد ما الجديدة توصل (السحب للتحديث).
  final bool reset;

  const LoadBalanceCheckEvent({this.reset = true});

  @override
  List<Object?> get props => [reset];
}
