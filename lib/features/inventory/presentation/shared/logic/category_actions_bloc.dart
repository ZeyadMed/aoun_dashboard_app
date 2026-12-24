import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../core/enum/status.dart';
import '../../../data/products_data_source.dart';
import '../../../models/inventory_change.dart';

/// حذف تصنيف — المنتجات اللي تحته بتفضل من غير تصنيف.
class DeleteCategoryEvent extends Equatable {
  final int categoryId;

  const DeleteCategoryEvent(this.categoryId);

  @override
  List<Object?> get props => [categoryId];
}

typedef CategoryActionsState = BaseState<int>;

/// `data` = التصنيف اللي اتحذف، و`metadata['message']` رسالة السيرفر.
class CategoryActionsBloc
    extends Bloc<DeleteCategoryEvent, CategoryActionsState> {
  final ProductsDataSource _dataSource;
  final InventoryChangeNotifier _changes;

  CategoryActionsBloc(this._dataSource, this._changes)
    : super(const BaseState()) {
    on<DeleteCategoryEvent>(_onDelete, transformer: droppable());
  }

  Future<void> _onDelete(
    DeleteCategoryEvent event,
    Emitter<CategoryActionsState> emit,
  ) async {
    emit(
      state.copyWith(
        status: Status.loading,
        data: event.categoryId,
        metadata: const {},
      ),
    );

    final result = await _dataSource.deleteCategory(event.categoryId);

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (message) {
        // المنتجات اللي كانت تحته بقت من غير تصنيف → ليستة المنتجات كمان.
        _changes.notify(InventoryChange.category);
        emit(
          state.copyWith(
            status: Status.success,
            metadata: {'message': ?message},
          ),
        );
      },
    );
  }
}
