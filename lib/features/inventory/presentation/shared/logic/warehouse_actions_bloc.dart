import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../core/enum/status.dart';
import '../../../../../core/http/either.dart';
import '../../../../../core/http/failure.dart';
import '../../../../contracts/data/contract_lookups_data_source.dart';
import '../../../data/warehouses_data_source.dart';
import '../../../models/inventory_change.dart';
import '../../../models/warehouse_model.dart';

enum WarehouseAction { delete, deactivate }

sealed class WarehouseActionsEvent extends Equatable {
  final Warehouse warehouse;

  const WarehouseActionsEvent(this.warehouse);

  WarehouseAction get action;

  @override
  List<Object?> get props => [warehouse];
}

/// 409 لأي مخزن اتستخدم قبل كده → `metadata['conflict'] = true` والشاشة
/// بتعرض "إيقاف المخزن بدل الحذف".
class DeleteWarehouseEvent extends WarehouseActionsEvent {
  const DeleteWarehouseEvent(super.warehouse);

  @override
  WarehouseAction get action => WarehouseAction.delete;
}

/// `PUT` بنفس البيانات و`isActive: false`.
class DeactivateWarehouseEvent extends WarehouseActionsEvent {
  const DeactivateWarehouseEvent(super.warehouse);

  @override
  WarehouseAction get action => WarehouseAction.deactivate;
}

typedef WarehouseActionsState = BaseState<WarehouseAction>;

/// حذف مخزن أو إيقافه.
///
/// - `data`: الأكشن الحالي أو آخر أكشن خلص.
/// - `metadata['message']`: رسالة السيرفر بعد النجاح.
/// - `metadata['warehouse']`: المخزن اللي عليه الأكشن.
/// - `metadata['conflict']`: الحذف رجع 409 (المخزن مستخدم).
class WarehouseActionsBloc
    extends Bloc<WarehouseActionsEvent, WarehouseActionsState> {
  final WarehousesDataSource _dataSource;
  final ContractLookupsDataSource _lookups;
  final InventoryChangeNotifier _changes;

  WarehouseActionsBloc(this._dataSource, this._lookups, this._changes)
    : super(const BaseState()) {
    on<WarehouseActionsEvent>(_onAction, transformer: droppable());
  }

  bool get isBusy => state.status == Status.loading;

  Future<void> _onAction(
    WarehouseActionsEvent event,
    Emitter<WarehouseActionsState> emit,
  ) async {
    final warehouse = event.warehouse;
    emit(
      state.copyWith(
        status: Status.loading,
        data: event.action,
        metadata: {'warehouse': warehouse},
      ),
    );

    final result = switch (event) {
      DeleteWarehouseEvent() => await _dataSource.deleteWarehouse(warehouse.id),
      DeactivateWarehouseEvent() => (await _dataSource.updateWarehouse(
        warehouse.id,
        WarehouseFormRequest.from(warehouse, isActive: false),
      )).fold<Either<Failure, String?>>(Left.new, (_) => const Right(null)),
    };

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
          metadata: {
            'warehouse': warehouse,
            'conflict':
                event is DeleteWarehouseEvent &&
                failure is ValidationFailure &&
                failure.isConflict,
          },
        ),
      ),
      (message) {
        unawaited(_lookups.warehouses(refresh: true));
        _changes.notify(InventoryChange.warehouse);
        emit(
          state.copyWith(
            status: Status.success,
            metadata: {'warehouse': warehouse, 'message': ?message},
          ),
        );
      },
    );
  }
}
