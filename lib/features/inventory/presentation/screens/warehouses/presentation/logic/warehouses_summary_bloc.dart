import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../data/warehouses_data_source.dart';
import '../../../../../models/inventory_change.dart';
import '../../../../../models/warehouse_model.dart';

class LoadWarehousesSummaryEvent extends Equatable {
  /// `true`: بيفضّي الشاشة (أول فتح أو إعادة المحاولة). `false`: البيانات
  /// الحالية بتفضل ظاهرة (السحب للتحديث أو تغيير من شاشة تانية).
  final bool reset;

  const LoadWarehousesSummaryEvent({this.reset = true});

  @override
  List<Object?> get props => [reset];
}

typedef WarehousesSummaryState = BaseState<List<WarehouseSummary>>;

/// ملخص المخازن (`warehouses/summary`) — الشاشة الرئيسية للموديول.
///
/// بيتحدّث لوحده بعد أي إضافة/تعديل/حذف مخزن، وأي فاتورة شراء أو عقد
/// اتعمل أو اتلغى.
class WarehousesSummaryBloc
    extends Bloc<LoadWarehousesSummaryEvent, WarehousesSummaryState> {
  final WarehousesDataSource _dataSource;
  late final StreamSubscription<InventoryChange> _changesSub;

  WarehousesSummaryBloc(this._dataSource, InventoryChangeNotifier changes)
    : super(const BaseState()) {
    on<LoadWarehousesSummaryEvent>(_onLoad, transformer: restartable());
    _changesSub = changes
        .where({InventoryChange.warehouse, InventoryChange.stock})
        .listen((_) => add(const LoadWarehousesSummaryEvent(reset: false)));
  }

  /// كروت الـ KPI — مجموع المخازن اللي في الملخص.
  WarehousesTotals get totals => WarehousesTotals.of(state.data ?? const []);

  Future<void> _onLoad(
    LoadWarehousesSummaryEvent event,
    Emitter<WarehousesSummaryState> emit,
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
      (list) => emit(BaseState(status: Status.success, data: list)),
    );
  }

  @override
  Future<void> close() async {
    await _changesSub.cancel();
    return super.close();
  }
}
