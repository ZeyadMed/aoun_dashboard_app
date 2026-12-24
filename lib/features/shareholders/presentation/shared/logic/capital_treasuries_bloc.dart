import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../core/enum/status.dart';
import '../../../data/shareholders_data_source.dart';
import '../../../models/shareholder_model.dart';

class LoadCapitalTreasuriesEvent extends Equatable {
  const LoadCapitalTreasuriesEvent();

  @override
  List<Object?> get props => [];
}

typedef CapitalTreasuriesState = BaseState<List<CapitalTreasury>>;

/// `shareholders/treasuries-lookup` — لكل اختيار خزنة جوه الموديول.
class CapitalTreasuriesBloc
    extends Bloc<LoadCapitalTreasuriesEvent, CapitalTreasuriesState> {
  final ShareholdersDataSource _dataSource;

  CapitalTreasuriesBloc(this._dataSource) : super(const BaseState()) {
    on<LoadCapitalTreasuriesEvent>(_onLoad, transformer: restartable());
  }

  Future<void> _onLoad(
    LoadCapitalTreasuriesEvent event,
    Emitter<CapitalTreasuriesState> emit,
  ) async {
    emit(state.copyWith(status: Status.loading));

    final result = await _dataSource.getCapitalTreasuries();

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
