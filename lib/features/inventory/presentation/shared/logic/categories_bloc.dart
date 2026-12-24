import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../core/enum/status.dart';
import '../../../../../core/params/params.dart';
import '../../../data/products_data_source.dart';
import '../../../models/category_model.dart';
import '../../../models/inventory_change.dart';

/// [reset] = `false` بيسيب البيانات ظاهرة أثناء التحديث.
class LoadCategoriesEvent extends Equatable {
  final bool reset;

  const LoadCategoriesEvent({this.reset = true});

  @override
  List<Object?> get props => [reset];
}

typedef CategoriesState = BaseState<List<ProductCategory>>;

/// كل التصنيفات (`categories?pageSize=50`) — لشريط الـ Chips في المنتجات
/// واختيار التصنيف في فورم المنتج. بيتحدّث لوحده مع أي تغيير في التصنيفات.
class CategoriesBloc extends Bloc<LoadCategoriesEvent, CategoriesState> {
  final ProductsDataSource _dataSource;
  late final StreamSubscription<InventoryChange> _changesSub;

  static const int pageSize = 50;

  CategoriesBloc(this._dataSource, InventoryChangeNotifier changes)
    : super(const BaseState()) {
    on<LoadCategoriesEvent>(_onLoad, transformer: restartable());
    _changesSub = changes
        .where({InventoryChange.category})
        .listen((_) => add(const LoadCategoriesEvent(reset: false)));
  }

  List<ProductCategory> get all => state.data ?? const [];

  ProductCategory? byId(int? id) {
    if (id == null) return null;
    for (final c in all) {
      if (c.id == id) return c;
    }
    return null;
  }

  Future<void> _onLoad(
    LoadCategoriesEvent event,
    Emitter<CategoriesState> emit,
  ) async {
    emit(
      event.reset
          ? const BaseState(status: Status.loading)
          : state.copyWith(status: Status.loading),
    );

    final result = await _dataSource.getCategories(
      page: const PageParams(pageSize: pageSize),
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (page) => emit(BaseState(status: Status.success, data: page.data)),
    );
  }

  @override
  Future<void> close() async {
    await _changesSub.cancel();
    return super.close();
  }
}
