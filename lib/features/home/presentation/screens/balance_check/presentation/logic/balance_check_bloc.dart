import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../data/balance_check_data_source.dart';
import '../../data/balance_check_model_request.dart';
import 'balance_check_event.dart';

export 'balance_check_event.dart';

class BalanceCheckBloc
    extends Bloc<BalanceCheckEvent, BaseState<BalanceCheck>> {
  final BalanceCheckDataSource _dataSource;

  BalanceCheckBloc(this._dataSource) : super(const BaseState()) {
    on<LoadBalanceCheckEvent>(_onLoad, transformer: restartable());
  }

  Future<void> _onLoad(
    LoadBalanceCheckEvent event,
    Emitter<BaseState<BalanceCheck>> emit,
  ) async {
    emit(
      event.reset
          ? const BaseState(status: Status.loading)
          : state.copyWith(status: Status.loading),
    );

    final result = await _dataSource.getBalanceCheck();

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (data) => emit(BaseState(status: Status.success, data: data)),
    );
  }
}
