import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../data/direct_contract_data_source.dart';
import 'representative_rate_event.dart';

export 'representative_rate_event.dart';

typedef RepresentativeRateState = BaseState<num>;

/// بيجيب `profitRatePercent` للمندوب.
///
/// `restartable`: اختيار مندوب تاني بيلغي الطلب القديم. والـ listener
/// بيقارن `metadata['representativeId']` بالمندوب المختار دلوقتي، فأي رد
/// متأخر لمندوب قديم بيتجاهل. النسبة في `metadata['rate']` (`num?`).
class RepresentativeRateBloc
    extends Bloc<FetchRepresentativeRateEvent, RepresentativeRateState> {
  final DirectContractDataSource _dataSource;

  RepresentativeRateBloc(this._dataSource) : super(const BaseState()) {
    on<FetchRepresentativeRateEvent>(_onFetch, transformer: restartable());
  }

  Future<void> _onFetch(
    FetchRepresentativeRateEvent event,
    Emitter<RepresentativeRateState> emit,
  ) async {
    final meta = {'representativeId': event.representativeId};
    emit(state.copyWith(status: Status.loading, metadata: meta));

    final result = await _dataSource.representativeRate(event.representativeId);
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
          metadata: meta,
        ),
      ),
      // النسبة في الـ metadata لأن `copyWith` مبيقبلش `data: null`.
      (rate) => emit(
        state.copyWith(
          status: Status.success,
          metadata: {...meta, 'rate': rate},
        ),
      ),
    );
  }
}
