import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../data/vouchers_data_source.dart';
import '../../../../../models/voucher_model.dart';

class LoadCapitalClassificationsEvent extends Equatable {
  const LoadCapitalClassificationsEvent();

  @override
  List<Object?> get props => [];
}

typedef CapitalClassificationsState = BaseState<List<CapitalClassification>>;

/// تصنيفات رأس المال لسند المساهم (أول 50).
class CapitalClassificationsBloc
    extends Bloc<LoadCapitalClassificationsEvent, CapitalClassificationsState> {
  final VouchersDataSource _dataSource;

  CapitalClassificationsBloc(this._dataSource) : super(const BaseState()) {
    on<LoadCapitalClassificationsEvent>(_onLoad, transformer: restartable());
  }

  Future<void> _onLoad(
    LoadCapitalClassificationsEvent event,
    Emitter<CapitalClassificationsState> emit,
  ) async {
    emit(state.copyWith(status: Status.loading));

    final result = await _dataSource.getCapitalClassifications();

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (list) => emit(BaseState(status: Status.success, data: list)),
    );
  }
}
