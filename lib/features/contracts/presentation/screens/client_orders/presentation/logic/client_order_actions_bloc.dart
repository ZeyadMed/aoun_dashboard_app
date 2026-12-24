import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../models/contract_change.dart';
import '../../data/client_orders_data_source.dart';
import 'client_order_actions_event.dart';

export 'client_order_actions_event.dart';

typedef ClientOrderActionsState = BaseState<ClientOrderAction>;

/// رفض الطلب أو تحويله لعقود.
///
/// - `data`: الأكشن الحالي أو آخر أكشن خلص.
/// - `metadata['orderId']`: الطلب اللي الأكشن اتعمل عليه.
/// - `metadata['contractIds']`: العقود اللي اتعملت بعد التحويل.
class ClientOrderActionsBloc
    extends Bloc<ClientOrderActionsEvent, ClientOrderActionsState> {
  final ClientOrdersDataSource _dataSource;
  final ContractsChangeNotifier _changes;

  ClientOrderActionsBloc(this._dataSource, this._changes)
      : super(const BaseState()) {
    on<RejectClientOrderEvent>(_onReject, transformer: droppable());
    on<ConvertClientOrderEvent>(_onConvert, transformer: droppable());
  }

  Future<void> _onReject(
    RejectClientOrderEvent event,
    Emitter<ClientOrderActionsState> emit,
  ) async {
    _start(emit, event);

    final result = await _dataSource.reject(id: event.orderId);

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (_) => emit(state.copyWith(status: Status.success)),
    );
  }

  Future<void> _onConvert(
    ConvertClientOrderEvent event,
    Emitter<ClientOrderActionsState> emit,
  ) async {
    _start(emit, event);

    final result = await _dataSource.convert(
      id: event.orderId,
      request: event.request,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (converted) {
        _changes.notify(
          ContractsCreatedFromOrder(event.orderId, converted.contractIds),
        );
        emit(
          state.copyWith(
            status: Status.success,
            metadata: {
              'orderId': event.orderId,
              'contractIds': converted.contractIds,
            },
          ),
        );
      },
    );
  }

  void _start(
    Emitter<ClientOrderActionsState> emit,
    ClientOrderActionsEvent event,
  ) =>
      emit(
        state.copyWith(
          status: Status.loading,
          data: event.action,
          metadata: {'orderId': event.orderId},
        ),
      );
}
