import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../data/treasury_reports_data_source.dart';
import '../../../../../models/financial_separation_model.dart';
import '../../../../../models/treasury_change.dart';
import 'financial_separation_event.dart';

export 'financial_separation_event.dart';

typedef FinancialSeparationState = BaseState<FinancialSeparation>;

/// الفصل المالي (`financial-separation`) — للأدمن بس.
///
/// لازم [LoadFinancialSeparationEvent] بعد الإنشاء. بيتحدّث لوحده مع أي
/// تغيير في موديول الخزن.
class FinancialSeparationBloc
    extends Bloc<LoadFinancialSeparationEvent, FinancialSeparationState> {
  final TreasuryReportsDataSource _dataSource;
  late final StreamSubscription<TreasuryChange> _changesSub;

  FinancialSeparationBloc(this._dataSource, TreasuryChangeNotifier changes)
    : super(const BaseState()) {
    on<LoadFinancialSeparationEvent>(_onLoad, transformer: restartable());
    _changesSub = changes.changes.listen(
      (_) => add(const LoadFinancialSeparationEvent()),
    );
  }

  Future<void> _onLoad(
    LoadFinancialSeparationEvent event,
    Emitter<FinancialSeparationState> emit,
  ) async {
    emit(state.copyWith(status: Status.loading));
    final result = await _dataSource.getFinancialSeparation();
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (data) => emit(state.copyWith(status: Status.success, data: data)),
    );
  }

  @override
  Future<void> close() async {
    await _changesSub.cancel();
    return super.close();
  }
}
