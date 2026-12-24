import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../core/enum/status.dart';
import '../../../data/representatives_data_source.dart';
import '../../../models/representative_change.dart';
import '../../../models/representative_model.dart';
import 'sub_treasuries_event.dart';

export 'sub_treasuries_event.dart';

typedef SubTreasuriesState = BaseState<List<RepresentativeTreasury>>;

/// خزن المناديب وعمولاتهم (`representatives/sub-treasuries`).
///
/// بتستخدمه شاشة الخزن، وكروت ليستة المناديب (الرصيد والمستحق)، وملخص
/// التفاصيل، وكارت "خزنتي وعمولتي" للمندوب في الرئيسية. بيتحدّث لوحده
/// بعد أي صرف عمولة أو تعديل مندوب.
class SubTreasuriesBloc extends Bloc<LoadSubTreasuriesEvent, SubTreasuriesState> {
  final RepresentativesDataSource _dataSource;
  late final StreamSubscription<RepresentativeChange> _changesSub;

  SubTreasuriesBloc(this._dataSource, RepresentativesChangeNotifier changes)
      : super(const BaseState()) {
    on<LoadSubTreasuriesEvent>(_onLoad, transformer: restartable());
    _changesSub = changes.changes
        .listen((_) => add(const LoadSubTreasuriesEvent(reset: false)));
  }

  /// خزنة مندوب معيّن، و`null` لو مش موجودة أو لسه متحمّلتش.
  RepresentativeTreasury? of(int representativeId) {
    for (final t in state.data ?? const <RepresentativeTreasury>[]) {
      if (t.representativeId == representativeId) return t;
    }
    return null;
  }

  Future<void> _onLoad(
    LoadSubTreasuriesEvent event,
    Emitter<SubTreasuriesState> emit,
  ) async {
    emit(
      event.reset
          ? const BaseState(status: Status.loading)
          : state.copyWith(status: Status.loading),
    );

    final result = await _dataSource.getSubTreasuries();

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

  @override
  Future<void> close() async {
    await _changesSub.cancel();
    return super.close();
  }
}
