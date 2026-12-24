import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../data/treasuries_data_source.dart';
import '../../../../../models/treasury_change.dart';
import '../../../../../models/treasury_model.dart';
import 'treasury_details_event.dart';

export 'treasury_details_event.dart';

typedef TreasuryDetailsState = BaseState<Treasury>;

/// خزنة واحدة (`GET treasuries/{id}`) — هيدر شاشة التفاصيل، ومصدر فورم
/// التعديل لو اتفتح من غير بيانات.
///
/// بيتحدّث لوحده (من غير ما يفضّي الهيدر) بعد أي عملية في الموديول، لأن
/// أي حركة أو تحويل أو سند بيغيّر الرصيد.
class TreasuryDetailsBloc
    extends Bloc<LoadTreasuryDetailsEvent, TreasuryDetailsState> {
  final TreasuriesDataSource _dataSource;
  late final StreamSubscription<TreasuryChange> _changesSub;

  int? _id;

  TreasuryDetailsBloc(this._dataSource, TreasuryChangeNotifier changes)
    : super(const BaseState()) {
    on<LoadTreasuryDetailsEvent>(_onLoad, transformer: restartable());
    _changesSub = changes.changes.listen((_) {
      final id = _id;
      if (id != null) add(LoadTreasuryDetailsEvent(id, silent: true));
    });
  }

  Future<void> _onLoad(
    LoadTreasuryDetailsEvent event,
    Emitter<TreasuryDetailsState> emit,
  ) async {
    _id = event.id;
    emit(
      event.silent
          ? state.copyWith(status: Status.loading)
          : BaseState(status: Status.loading, data: event.initial),
    );

    final result = await _dataSource.getTreasury(event.id);

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (treasury) => emit(BaseState(status: Status.success, data: treasury)),
    );
  }

  @override
  Future<void> close() async {
    await _changesSub.cancel();
    return super.close();
  }
}
