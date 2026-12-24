import 'package:equatable/equatable.dart';

/// `abstract` عشان الـ bloc بيضيف حدث داخلي للتحديث من الفورم.
abstract class RepresentativeDetailsEvent extends Equatable {
  const RepresentativeDetailsEvent();

  @override
  List<Object?> get props => [];
}

/// بتحمّل بيانات المندوب.
class LoadRepresentativeDetailsEvent extends RepresentativeDetailsEvent {
  final int id;

  /// `true`: البيانات الحالية بتفضل ظاهرة (السحب للتحديث).
  final bool silent;

  const LoadRepresentativeDetailsEvent(this.id, {this.silent = false});

  @override
  List<Object?> get props => [id, silent];
}
