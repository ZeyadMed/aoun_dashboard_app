import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../core/enum/status.dart';
import '../../../data/warehouses_data_source.dart';
import '../../../models/inventory_change.dart';
import '../../../models/stock_alert_model.dart';

class LoadStockAlertsEvent extends Equatable {
  final bool reset;

  const LoadStockAlertsEvent({this.reset = true});

  @override
  List<Object?> get props => [reset];
}

typedef StockAlertsState = BaseState<StockAlertsResponse>;

/// تنبيهات المخزون (كل المنتجات النشطة من غير `level`) — الفلترة بالمستوى
/// بتحصل في الشاشة، والـ summary دايماً على كل المنتجات.
///
/// بيتحدّث لوحده مع أي تغيير في المنتجات أو الكميات (فاتورة شراء / عقد).
class StockAlertsBloc extends Bloc<LoadStockAlertsEvent, StockAlertsState> {
  final WarehousesDataSource _dataSource;
  late final StreamSubscription<InventoryChange> _changesSub;

  StockAlertsBloc(this._dataSource, InventoryChangeNotifier changes)
    : super(const BaseState()) {
    on<LoadStockAlertsEvent>(_onLoad, transformer: restartable());
    _changesSub = changes
        .where({InventoryChange.product, InventoryChange.stock})
        .listen((_) => add(const LoadStockAlertsEvent(reset: false)));
  }

  Future<void> _onLoad(
    LoadStockAlertsEvent event,
    Emitter<StockAlertsState> emit,
  ) async {
    emit(
      event.reset
          ? const BaseState(status: Status.loading)
          : state.copyWith(status: Status.loading),
    );

    final result = await _dataSource.getAlerts();

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (res) => emit(BaseState(status: Status.success, data: res)),
    );
  }

  @override
  Future<void> close() async {
    await _changesSub.cancel();
    return super.close();
  }
}
