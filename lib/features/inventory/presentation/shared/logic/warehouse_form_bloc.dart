import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../core/enum/status.dart';
import '../../../../contracts/data/contract_lookups_data_source.dart';
import '../../../data/warehouses_data_source.dart';
import '../../../models/inventory_change.dart';
import '../../../models/warehouse_model.dart';

/// إضافة مخزن ([warehouseId] = `null`) أو تعديله.
class SaveWarehouseEvent extends Equatable {
  final int? warehouseId;
  final WarehouseFormRequest request;

  const SaveWarehouseEvent(this.request, {this.warehouseId});

  @override
  List<Object?> get props => [warehouseId, request];
}

typedef WarehouseFormState = BaseState<Warehouse>;

/// حفظ المخزن. `data` بعد النجاح = المخزن زي ما السيرفر رجّعه.
///
/// بعد النجاح: كاش `warehouses/lookup` بيتحدّث (عشان الاسم/الحالة الجديدة
/// تظهر في فورم العقد والفاتورة)، والملخص وفلتر المخازن بيتحدّثوا لوحدهم.
class WarehouseFormBloc extends Bloc<SaveWarehouseEvent, WarehouseFormState> {
  final WarehousesDataSource _dataSource;
  final ContractLookupsDataSource _lookups;
  final InventoryChangeNotifier _changes;

  WarehouseFormBloc(this._dataSource, this._lookups, this._changes)
    : super(const BaseState()) {
    on<SaveWarehouseEvent>(_onSave, transformer: droppable());
  }

  Future<void> _onSave(
    SaveWarehouseEvent event,
    Emitter<WarehouseFormState> emit,
  ) async {
    emit(state.copyWith(status: Status.loading));

    final id = event.warehouseId;
    final result = id == null
        ? await _dataSource.createWarehouse(event.request)
        : await _dataSource.updateWarehouse(id, event.request);

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (warehouse) {
        unawaited(_lookups.warehouses(refresh: true));
        _changes.notify(InventoryChange.warehouse);
        emit(state.copyWith(status: Status.success, data: warehouse));
      },
    );
  }
}
