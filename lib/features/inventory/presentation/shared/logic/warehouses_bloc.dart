import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../core/enum/status.dart';
import '../../../data/warehouses_data_source.dart';
import '../../../models/inventory_change.dart';
import '../../../models/warehouse_model.dart';

class LoadWarehousesEvent extends Equatable {
  final bool reset;

  const LoadWarehousesEvent({this.reset = true});

  @override
  List<Object?> get props => [reset];
}

typedef WarehousesState = BaseState<List<Warehouse>>;

/// كل المخازن (`GET warehouses`) — لفلتر المخزن في الجرد. للمندوب: مخازن
/// نشاطه بس (غيرها السيرفر بيرجع عليه 404 في الجرد).
///
/// بيتحدّث لوحده بعد أي إضافة/تعديل/حذف مخزن.
class WarehousesBloc extends Bloc<LoadWarehousesEvent, WarehousesState> {
  final WarehousesDataSource _dataSource;
  late final StreamSubscription<InventoryChange> _changesSub;

  WarehousesBloc(this._dataSource, InventoryChangeNotifier changes)
    : super(const BaseState()) {
    on<LoadWarehousesEvent>(_onLoad, transformer: restartable());
    _changesSub = changes
        .where({InventoryChange.warehouse})
        .listen((_) => add(const LoadWarehousesEvent(reset: false)));
  }

  List<Warehouse> get all => state.data ?? const [];

  Future<void> _onLoad(
    LoadWarehousesEvent event,
    Emitter<WarehousesState> emit,
  ) async {
    emit(
      event.reset
          ? const BaseState(status: Status.loading)
          : state.copyWith(status: Status.loading),
    );

    final result = await _dataSource.getWarehouses();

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
