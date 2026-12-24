import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../../contracts/data/contract_lookups_data_source.dart';
import '../../../../../data/products_data_source.dart';
import '../../../../../models/inventory_change.dart';
import '../../../../../models/product_model.dart';

/// إضافة منتج ([productId] = `null`) أو تعديله.
class SaveProductEvent extends Equatable {
  final int? productId;
  final ProductFormRequest request;

  const SaveProductEvent(this.request, {this.productId});

  @override
  List<Object?> get props => [productId, request];
}

typedef ProductFormState = BaseState<Product>;

/// حفظ المنتج (multipart). `data` بعد النجاح = المنتج زي ما السيرفر رجّعه.
///
/// `metadata['progress']` (0 لـ 1) نسبة رفع الطلب أثناء الحفظ — من
/// `onSendProgress`.
///
/// بعد النجاح: كاش `products/lookup` بيتحدّث، والليستة والتفاصيل
/// والتنبيهات بيتحدّثوا لوحدهم.
class ProductFormBloc extends Bloc<SaveProductEvent, ProductFormState> {
  final ProductsDataSource _dataSource;
  final ContractLookupsDataSource _lookups;
  final InventoryChangeNotifier _changes;

  ProductFormBloc(this._dataSource, this._lookups, this._changes)
    : super(const BaseState()) {
    on<SaveProductEvent>(_onSave, transformer: droppable());
  }

  double get progress => (state.metadata['progress'] as double?) ?? 0;

  Future<void> _onSave(
    SaveProductEvent event,
    Emitter<ProductFormState> emit,
  ) async {
    emit(state.copyWith(status: Status.loading, metadata: {'progress': 0.0}));

    // بيتحدّث كل 5% بس، عشان الـ rebuild ميبقاش مع كل chunk.
    var lastStep = 0;
    void onProgress(double value) {
      final step = (value * 20).floor();
      if (step == lastStep || emit.isDone) return;
      lastStep = step;
      emit(state.copyWith(metadata: {'progress': value}));
    }

    final id = event.productId;
    final result = id == null
        ? await _dataSource.createProduct(event.request, onProgress: onProgress)
        : await _dataSource.updateProduct(
            id,
            event.request,
            onProgress: onProgress,
          );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
          metadata: const {},
        ),
      ),
      (product) {
        unawaited(_lookups.products(refresh: true));
        _changes.notify(InventoryChange.product);
        emit(
          state.copyWith(
            status: Status.success,
            data: product,
            metadata: {'progress': 1.0},
          ),
        );
      },
    );
  }
}
