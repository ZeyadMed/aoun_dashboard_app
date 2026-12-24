import 'package:equatable/equatable.dart';

sealed class RepresentativeStatementEvent extends Equatable {
  const RepresentativeStatementEvent();

  @override
  List<Object?> get props => [];
}

/// بتحمّل أول صفحة من الكشف.
class LoadStatementEvent extends RepresentativeStatementEvent {
  /// `false`: البيانات الحالية بتفضل ظاهرة (السحب للتحديث).
  final bool reset;

  const LoadStatementEvent({this.reset = true});

  @override
  List<Object?> get props => [reset];
}

class LoadMoreStatementEvent extends RepresentativeStatementEvent {
  const LoadMoreStatementEvent();
}

/// بحث باسم العميل (400ms). بيأثر على العقود والـ totals بس، مش الملخص.
class SearchStatementEvent extends RepresentativeStatementEvent {
  final String search;

  const SearchStatementEvent(this.search);

  @override
  List<Object?> get props => [search];
}

/// للأدمن: بيغيّر المندوب المعروض. 0 = "الإدارة".
class SelectStatementRepresentativeEvent extends RepresentativeStatementEvent {
  final int representativeId;

  const SelectStatementRepresentativeEvent(this.representativeId);

  @override
  List<Object?> get props => [representativeId];
}
