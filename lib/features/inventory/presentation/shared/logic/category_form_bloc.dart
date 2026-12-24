import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../core/enum/status.dart';
import '../../../data/products_data_source.dart';
import '../../../models/category_model.dart';
import '../../../models/inventory_change.dart';

/// إضافة تصنيف ([categoryId] = `null`) أو تعديله.
class SaveCategoryEvent extends Equatable {
  final int? categoryId;
  final String name;

  const SaveCategoryEvent(this.name, {this.categoryId});

  @override
  List<Object?> get props => [categoryId, name];
}

typedef CategoryFormState = BaseState<ProductCategory>;

/// حفظ التصنيف. `data` بعد النجاح = التصنيف (عشان يتختار في فورم المنتج).
///
/// 400 "الاسم مطلوب." و409 "يوجد تصنيف بنفس الاسم..." بيظهروا تحت الحقل.
class CategoryFormBloc extends Bloc<SaveCategoryEvent, CategoryFormState> {
  final ProductsDataSource _dataSource;
  final InventoryChangeNotifier _changes;

  CategoryFormBloc(this._dataSource, this._changes) : super(const BaseState()) {
    on<SaveCategoryEvent>(_onSave, transformer: droppable());
  }

  Future<void> _onSave(
    SaveCategoryEvent event,
    Emitter<CategoryFormState> emit,
  ) async {
    emit(state.copyWith(status: Status.loading));

    final id = event.categoryId;
    final result = id == null
        ? await _dataSource.createCategory(event.name)
        : await _dataSource.updateCategory(id, event.name);

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (category) {
        _changes.notify(InventoryChange.category);
        emit(state.copyWith(status: Status.success, data: category));
      },
    );
  }
}
