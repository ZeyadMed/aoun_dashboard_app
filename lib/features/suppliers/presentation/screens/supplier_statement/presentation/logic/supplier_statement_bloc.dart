import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../data/suppliers_data_source.dart';
import '../../../../../models/supplier_change.dart';
import '../../../../../models/supplier_statement_model.dart';
import 'supplier_statement_event.dart';

export 'supplier_statement_event.dart';

typedef SupplierStatementState = BaseState<SupplierStatement>;

/// كشف حساب مورد. الفلتر الحالي في `metadata['filter']`، وأي تغيير في
/// الموديول (دفعة، فاتورة، تعديل المورد) بيحمّله تاني من غير ما يفضّيه.
class SupplierStatementBloc
    extends Bloc<SupplierStatementEvent, SupplierStatementState> {
  final SuppliersDataSource _dataSource;
  final int supplierId;
  StreamSubscription<SupplierChange>? _changesSub;

  SupplierStatementBloc(
    this._dataSource,
    SupplierChangeNotifier changes, {
    required this.supplierId,
  }) : super(
         const BaseState(metadata: {'filter': SupplierStatementFilter()}),
       ) {
    on<LoadSupplierStatementEvent>(_onLoad, transformer: restartable());
    on<ChangeSupplierStatementFilterEvent>(_onFilter);
    _changesSub = changes.changes.listen(
      (_) => add(const LoadSupplierStatementEvent(silent: true)),
    );
  }

  SupplierStatementFilter get filter =>
      state.metadata['filter'] as SupplierStatementFilter? ??
      const SupplierStatementFilter();

  void _onFilter(
    ChangeSupplierStatementFilterEvent event,
    Emitter<SupplierStatementState> emit,
  ) {
    if (event.filter == filter) return;
    emit(state.copyWith(metadata: {'filter': event.filter}));
    add(const LoadSupplierStatementEvent(silent: true));
  }

  Future<void> _onLoad(
    LoadSupplierStatementEvent event,
    Emitter<SupplierStatementState> emit,
  ) async {
    emit(
      event.silent
          ? state.copyWith(status: Status.loading)
          : BaseState(status: Status.loading, metadata: {'filter': filter}),
    );

    final result = await _dataSource.getStatement(supplierId, filter: filter);

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (statement) =>
          emit(state.copyWith(status: Status.success, data: statement)),
    );
  }

  @override
  Future<void> close() async {
    await _changesSub?.cancel();
    return super.close();
  }
}
