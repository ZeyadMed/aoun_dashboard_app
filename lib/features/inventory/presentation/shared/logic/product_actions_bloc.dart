import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../core/enum/status.dart';
import '../../../../../core/http/either.dart';
import '../../../../../core/http/failure.dart';
import '../../../../contracts/data/contract_lookups_data_source.dart';
import '../../../data/products_data_source.dart';
import '../../../models/inventory_change.dart';
import '../../../models/product_model.dart';

enum ProductAction { delete, deactivate }

sealed class ProductActionsEvent extends Equatable {
  final Product product;

  const ProductActionsEvent(this.product);

  ProductAction get action;

  @override
  List<Object?> get props => [product];
}

/// 409 لأي منتج اتستخدم قبل كده → `metadata['conflict'] = true` والشاشة
/// بتعرض "إيقاف المنتج".
class DeleteProductEvent extends ProductActionsEvent {
  const DeleteProductEvent(super.product);

  @override
  ProductAction get action => ProductAction.delete;
}

/// `PUT` بنفس البيانات و`isActive=false`، ومن غير صورة.
class DeactivateProductEvent extends ProductActionsEvent {
  const DeactivateProductEvent(super.product);

  @override
  ProductAction get action => ProductAction.deactivate;
}

typedef ProductActionsState = BaseState<ProductAction>;

/// حذف منتج أو إيقافه.
///
/// - `metadata['message']`: رسالة السيرفر بعد النجاح.
/// - `metadata['product']`: المنتج اللي عليه الأكشن.
/// - `metadata['conflict']`: الحذف رجع 409 (المنتج مستخدم).
class ProductActionsBloc
    extends Bloc<ProductActionsEvent, ProductActionsState> {
  final ProductsDataSource _dataSource;
  final ContractLookupsDataSource _lookups;
  final InventoryChangeNotifier _changes;

  ProductActionsBloc(this._dataSource, this._lookups, this._changes)
    : super(const BaseState()) {
    on<ProductActionsEvent>(_onAction, transformer: droppable());
  }

  bool get isBusy => state.status == Status.loading;

  Future<void> _onAction(
    ProductActionsEvent event,
    Emitter<ProductActionsState> emit,
  ) async {
    final product = event.product;
    emit(
      state.copyWith(
        status: Status.loading,
        data: event.action,
        metadata: {'product': product},
      ),
    );

    final result = switch (event) {
      DeleteProductEvent() => await _dataSource.deleteProduct(product.id),
      DeactivateProductEvent() => (await _dataSource.updateProduct(
        product.id,
        ProductFormRequest.from(product, isActive: false),
      )).fold<Either<Failure, String?>>(Left.new, (_) => const Right(null)),
    };

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
          metadata: {
            'product': product,
            'conflict':
                event is DeleteProductEvent &&
                failure is ValidationFailure &&
                failure.isConflict,
          },
        ),
      ),
      (message) {
        unawaited(_lookups.products(refresh: true));
        _changes.notify(InventoryChange.product);
        emit(
          state.copyWith(
            status: Status.success,
            metadata: {'product': product, 'message': ?message},
          ),
        );
      },
    );
  }
}
