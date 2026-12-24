import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../data/products_data_source.dart';
import '../../../../../data/warehouses_data_source.dart';
import '../../../../../models/inventory_change.dart';
import '../../../../../models/product_model.dart';
import '../../../../../models/stock_alert_model.dart';

class LoadProductDetailsEvent extends Equatable {
  final bool reset;

  const LoadProductDetailsEvent({this.reset = true});

  @override
  List<Object?> get props => [reset];
}

typedef ProductDetailsState = BaseState<Product>;

/// تفاصيل المنتج + رصيده.
///
/// `products/{id}` مفيهوش كمية، فالرصيد بييجي من `inventory/alerts` (كل
/// المنتجات) بالبحث بـ `productId` — الاتنين بيتطلبوا مع بعض. المنتج
/// الموقوف مش بيظهر في التنبيهات.
///
/// - `metadata['stock']`: `StockAlert?` — `null` لو المنتج مش في التنبيهات.
/// - `metadata['stockFailed']`: طلب الرصيد فشل (التفاصيل بتظهر عادي).
///
/// لو [initial] اتبعت (من كارت المنتج) البيانات بتظهر على طول والطلب بيحدّثها.
class ProductDetailsBloc
    extends Bloc<LoadProductDetailsEvent, ProductDetailsState> {
  final ProductsDataSource _products;
  final WarehousesDataSource _warehouses;
  final int productId;
  late final StreamSubscription<InventoryChange> _changesSub;

  ProductDetailsBloc(
    this._products,
    this._warehouses,
    InventoryChangeNotifier changes, {
    required this.productId,
    Product? initial,
  }) : super(BaseState(data: initial)) {
    on<LoadProductDetailsEvent>(_onLoad, transformer: restartable());
    _changesSub = changes
        .where({
          InventoryChange.product,
          InventoryChange.category,
          InventoryChange.stock,
        })
        .listen((_) => add(const LoadProductDetailsEvent(reset: false)));
  }

  StockAlert? get stock => state.metadata['stock'] as StockAlert?;

  bool get stockFailed => state.metadata['stockFailed'] == true;

  /// الرصيد لسه بيتحمّل لأول مرة.
  bool get stockLoading => !state.metadata.containsKey('stockFailed');

  Future<void> _onLoad(
    LoadProductDetailsEvent event,
    Emitter<ProductDetailsState> emit,
  ) async {
    emit(
      event.reset && state.data == null
          ? const BaseState(status: Status.loading)
          : state.copyWith(status: Status.loading),
    );

    final (product, alerts) = await (
      _products.getProduct(productId),
      _warehouses.getAlerts(),
    ).wait;

    final metadata = alerts.fold<Map<String, dynamic>>(
      (_) => {'stockFailed': true},
      (res) => {'stockFailed': false, 'stock': res.ofProduct(productId)},
    );

    product.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
          metadata: metadata,
        ),
      ),
      (p) =>
          emit(BaseState(status: Status.success, data: p, metadata: metadata)),
    );
  }

  @override
  Future<void> close() async {
    await _changesSub.cancel();
    return super.close();
  }
}
