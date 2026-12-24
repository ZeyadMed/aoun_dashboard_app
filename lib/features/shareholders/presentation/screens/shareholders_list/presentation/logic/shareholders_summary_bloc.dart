import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../data/shareholders_data_source.dart';
import '../../../../../models/shareholder_change.dart';
import '../../../../../models/shareholder_model.dart';

class LoadShareholdersSummaryEvent extends Equatable {
  /// `false`: الكروت الحالية بتفضل ظاهرة.
  final bool reset;

  const LoadShareholdersSummaryEvent({this.reset = true});

  @override
  List<Object?> get props => [reset];
}

typedef ShareholdersSummaryState = BaseState<ShareholdersSummary>;

/// كروت الملخص فوق قائمة المساهمين — بتتحدّث بعد أي عملية في الموديول.
class ShareholdersSummaryBloc
    extends Bloc<LoadShareholdersSummaryEvent, ShareholdersSummaryState> {
  final ShareholdersDataSource _dataSource;
  late final StreamSubscription<ShareholderChange> _changesSub;

  ShareholdersSummaryBloc(this._dataSource, ShareholderChangeNotifier changes)
    : super(const BaseState()) {
    on<LoadShareholdersSummaryEvent>(_onLoad, transformer: restartable());
    _changesSub = changes.figures.listen(
      (_) => add(const LoadShareholdersSummaryEvent(reset: false)),
    );
  }

  Future<void> _onLoad(
    LoadShareholdersSummaryEvent event,
    Emitter<ShareholdersSummaryState> emit,
  ) async {
    emit(
      event.reset
          ? const BaseState(status: Status.loading)
          : state.copyWith(status: Status.loading),
    );

    final result = await _dataSource.getSummary();

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (summary) => emit(BaseState(status: Status.success, data: summary)),
    );
  }

  @override
  Future<void> close() async {
    await _changesSub.cancel();
    return super.close();
  }
}
