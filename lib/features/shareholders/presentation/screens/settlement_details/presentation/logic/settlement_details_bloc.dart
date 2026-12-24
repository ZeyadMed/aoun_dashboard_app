import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../data/shareholder_profits_data_source.dart';
import '../../../../../models/profit_settlement_model.dart';

class LoadSettlementDetailsEvent extends Equatable {
  const LoadSettlementDetailsEvent();

  @override
  List<Object?> get props => [];
}

typedef SettlementDetailsState = BaseState<ProfitSettlement>;

/// تفاصيل تسوية (`profit-settlements/{id}`). لو [initial] موجود (نتيجة
/// التنفيذ) مفيش طلب.
class SettlementDetailsBloc
    extends Bloc<LoadSettlementDetailsEvent, SettlementDetailsState> {
  final ShareholderProfitsDataSource _dataSource;
  final int settlementId;

  SettlementDetailsBloc(
    this._dataSource, {
    required this.settlementId,
    ProfitSettlement? initial,
  }) : super(
         initial == null
             ? const BaseState()
             : BaseState(status: Status.success, data: initial),
       ) {
    on<LoadSettlementDetailsEvent>(_onLoad, transformer: restartable());
  }

  Future<void> _onLoad(
    LoadSettlementDetailsEvent event,
    Emitter<SettlementDetailsState> emit,
  ) async {
    emit(state.copyWith(status: Status.loading));

    final result = await _dataSource.getSettlement(settlementId);

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (settlement) => emit(BaseState(status: Status.success, data: settlement)),
    );
  }
}
