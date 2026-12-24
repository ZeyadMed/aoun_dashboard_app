import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../core/enum/status.dart';
import '../../../data/treasuries_data_source.dart';
import '../../../models/treasury_change.dart';
import '../../../models/treasury_model.dart';

/// [reset] = `true` بيفضّي الليستة (أول فتح أو إعادة المحاولة)، و`false`
/// بيسيب البيانات ظاهرة (السحب للتحديث أو تغيير من شاشة تانية).
class LoadTreasuriesEvent extends Equatable {
  final bool reset;

  const LoadTreasuriesEvent({this.reset = true});

  @override
  List<Object?> get props => [reset];
}

typedef TreasuriesState = BaseState<List<Treasury>>;

/// كل الخزن (`GET treasuries`) — مصدر ليستة الخزن ومصدر الـ pickers.
///
/// بيتحدّث لوحده بعد أي عملية في الموديول (الأرصدة بتتغيّر).
class TreasuriesBloc extends Bloc<LoadTreasuriesEvent, TreasuriesState> {
  final TreasuriesDataSource _dataSource;
  late final StreamSubscription<TreasuryChange> _changesSub;

  TreasuriesBloc(this._dataSource, TreasuryChangeNotifier changes)
    : super(const BaseState()) {
    on<LoadTreasuriesEvent>(_onLoad, transformer: restartable());
    _changesSub = changes.changes.listen(
      (_) => add(const LoadTreasuriesEvent(reset: false)),
    );
  }

  List<Treasury> get all => state.data ?? const [];

  /// الخزن اللي تنفع تتختار في picker: مفعّلة ومش أرباح.
  List<Treasury> get selectable => all.where((t) => t.isSelectable).toList();

  Treasury? byId(int? id) {
    if (id == null) return null;
    for (final t in all) {
      if (t.id == id) return t;
    }
    return null;
  }

  Future<void> _onLoad(
    LoadTreasuriesEvent event,
    Emitter<TreasuriesState> emit,
  ) async {
    emit(
      event.reset
          ? const BaseState(status: Status.loading)
          : state.copyWith(status: Status.loading),
    );

    final result = await _dataSource.getTreasuries();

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
