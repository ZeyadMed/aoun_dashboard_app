import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../core/enum/status.dart';
import '../../../../../core/http/either.dart';
import '../../../../../core/http/failure.dart';
import '../../../data/commission_payouts_data_source.dart';
import '../../../models/representative_change.dart';
import 'commission_payout_actions_event.dart';

export 'commission_payout_actions_event.dart';

typedef CommissionPayoutActionsState = BaseState<CommissionAction>;

/// صرف عمولة، وتعديل سندها، وحذفه.
///
/// بعد النجاح بيبلّغ [RepresentativesChangeNotifier] بـ [CommissionChanged]،
/// فالخزن وكشف الحساب وسجل الصرف بيتحدّثوا لوحدهم.
///
/// - `data`: الأكشن الحالي أو آخر أكشن خلص.
/// - `metadata['result']`: `CommissionPayoutResult` بعد الصرف.
class CommissionPayoutActionsBloc
    extends Bloc<CommissionPayoutActionsEvent, CommissionPayoutActionsState> {
  final CommissionPayoutsDataSource _dataSource;
  final RepresentativesChangeNotifier _changes;

  CommissionPayoutActionsBloc(this._dataSource, this._changes)
      : super(const BaseState()) {
    // `droppable`: الضغطة التانية أثناء الحفظ بتتجاهل — من غيرها العمولة
    // كانت ممكن تتصرف مرتين.
    on<PayCommissionEvent>(
      (event, emit) => _run(
        emit,
        event,
        () => _dataSource.payCommission(event.representativeId, event.request),
      ),
      transformer: droppable(),
    );
    on<UpdateCommissionPayoutEvent>(
      (event, emit) => _run(
        emit,
        event,
        () => _dataSource.updatePayout(event.voucherId, event.request),
      ),
      transformer: droppable(),
    );
    on<DeleteCommissionPayoutEvent>(
      (event, emit) => _run(
        emit,
        event,
        () => _dataSource.deletePayout(event.voucherId),
      ),
      transformer: droppable(),
    );
  }

  bool get isBusy => state.status == Status.loading;

  Future<void> _run<T>(
    Emitter<CommissionPayoutActionsState> emit,
    CommissionPayoutActionsEvent event,
    Future<Either<Failure, T>> Function() request,
  ) async {
    emit(
      state.copyWith(
        status: Status.loading,
        data: event.action,
        metadata: const {},
      ),
    );

    final result = await request();

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (value) {
        _changes.notify(CommissionChanged(event.representativeId));
        emit(
          state.copyWith(status: Status.success, metadata: {'result': value}),
        );
      },
    );
  }
}
