import 'package:equatable/equatable.dart';

import '../../../../../models/supplier_statement_model.dart';

sealed class SupplierStatementEvent extends Equatable {
  const SupplierStatementEvent();

  @override
  List<Object?> get props => [];
}

/// [silent]: البيانات الحالية بتفضل ظاهرة (السحب للتحديث أو تغيير من
/// شاشة تانية).
class LoadSupplierStatementEvent extends SupplierStatementEvent {
  final bool silent;

  const LoadSupplierStatementEvent({this.silent = false});

  @override
  List<Object?> get props => [silent];
}

class ChangeSupplierStatementFilterEvent extends SupplierStatementEvent {
  final SupplierStatementFilter filter;

  const ChangeSupplierStatementFilterEvent(this.filter);

  @override
  List<Object?> get props => [filter];
}
