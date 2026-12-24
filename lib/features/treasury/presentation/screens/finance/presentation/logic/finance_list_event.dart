import 'package:equatable/equatable.dart';

import '../../../../../models/finance_entry_model.dart';

sealed class FinanceListEvent extends Equatable {
  const FinanceListEvent();

  @override
  List<Object?> get props => [];
}

/// أول حدث: بيحدد نوع الليستة (مصروفات/إيرادات) وبيحمّل أول صفحة.
class InitFinanceListEvent extends FinanceListEvent {
  final FinanceKind kind;

  const InitFinanceListEvent(this.kind);

  @override
  List<Object?> get props => [kind];
}

/// بيحمّل أول صفحة. [reset] = `false` بيسيب البيانات ظاهرة (السحب للتحديث
/// أو تغيير من شاشة تانية).
class LoadFinanceListEvent extends FinanceListEvent {
  final bool reset;

  const LoadFinanceListEvent({this.reset = true});

  @override
  List<Object?> get props => [reset];
}

class LoadMoreFinanceListEvent extends FinanceListEvent {
  const LoadMoreFinanceListEvent();
}

/// فلاتر جديدة — بتعيد التحميل من الأول.
class ChangeFinanceFilterEvent extends FinanceListEvent {
  final FinanceFilter filter;

  const ChangeFinanceFilterEvent(this.filter);

  @override
  List<Object?> get props => [filter];
}
