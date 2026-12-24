import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../data/warehouses_data_source.dart';
import '../../../../../models/inventory_change.dart';
import '../../../../../models/warehouse_model.dart';

class LoadWarehouseDetailsEvent extends Equatable {
  final bool reset;

  const LoadWarehouseDetailsEvent({this.reset = true});

  @override
  List<Object?> get props => [reset];
}

typedef WarehouseDetailsState = BaseState<Warehouse>;

/// بيانات المخزن في الـ Header.
///
/// لو [initial] اتبعت (من كارت الملخص) بيظهر على طول من غير طلب، وإلا
/// `GET warehouses/{id}` (404 "المخزن غير موجود" لو مش موجود أو المندوب
/// ملوش حركات فيه). بيتحدّث لوحده بعد تعديل المخزن.
class WarehouseDetailsBloc
    extends Bloc<LoadWarehouseDetailsEvent, WarehouseDetailsState> {
  final WarehousesDataSource _dataSource;
  final int warehouseId;
  late final StreamSubscription<InventoryChange> _changesSub;

  WarehouseDetailsBloc(
    this._dataSource,
    InventoryChangeNotifier changes, {
    required this.warehouseId,
    Warehouse? initial,
  }) : super(
         initial == null
             ? const BaseState()
             : BaseState(status: Status.success, data: initial),
       ) {
    on<LoadWarehouseDetailsEvent>(_onLoad, transformer: restartable());
    _changesSub = changes
        .where({InventoryChange.warehouse})
        .listen((_) => add(const LoadWarehouseDetailsEvent(reset: false)));
  }

  Future<void> _onLoad(
    LoadWarehouseDetailsEvent event,
    Emitter<WarehouseDetailsState> emit,
  ) async {
    emit(
      event.reset
          ? const BaseState(status: Status.loading)
          : state.copyWith(status: Status.loading),
    );

    final result = await _dataSource.getWarehouse(warehouseId);

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (warehouse) => emit(BaseState(status: Status.success, data: warehouse)),
    );
  }

  @override
  Future<void> close() async {
    await _changesSub.cancel();
    return super.close();
  }
}
