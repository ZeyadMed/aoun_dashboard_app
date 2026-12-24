import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../data/client_details_data_source.dart';
import '../../data/client_details_model_request.dart';
import 'client_statement_event.dart';

export 'client_statement_event.dart';

typedef ClientStatementState = BaseState<ClientStatement>;

/// كشف الحساب المختصر لعقد.
///
/// `success` مع `data == null` معناها إن العميل ملهوش عقود (حالة فاضية).
class ClientStatementBloc
    extends Bloc<LoadClientStatementEvent, ClientStatementState> {
  final ClientDetailsDataSource _dataSource;

  ClientStatementBloc(this._dataSource) : super(const BaseState()) {
    on<LoadClientStatementEvent>(_onLoad, transformer: restartable());
  }

  Future<void> _onLoad(
    LoadClientStatementEvent event,
    Emitter<ClientStatementState> emit,
  ) async {
    emit(state.copyWith(status: Status.loading));

    final result = await _dataSource.getStatement(
      clientId: event.clientId,
      contractId: event.contractId,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      // `BaseState` جديدة مش `copyWith`، لأن `copyWith(data: null)`
      // بيحتفظ بالكشف القديم بدل ما يفضّيه.
      (statement) => emit(
        BaseState<ClientStatement>(status: Status.success, data: statement),
      ),
    );
  }
}
