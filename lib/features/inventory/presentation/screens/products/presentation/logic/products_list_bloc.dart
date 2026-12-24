import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/http/either.dart';
import '../../../../../../../core/http/failure.dart';
import '../../../../../../../core/params/params.dart';
import '../../../../../data/products_data_source.dart';
import '../../../../../models/inventory_change.dart';
import '../../../../../models/product_model.dart';
import 'products_list_event.dart';

export 'products_list_event.dart';

/// ليستة المنتجات: بحث في الاسم والوصف (400ms)، وفلتر بالتصنيف، وتحميل
/// صفحات. الأحدث الأول، النشط والموقوف.
///
/// بتتحدّث لوحدها بعد أي تغيير في المنتجات أو التصنيفات.
class ProductsListBloc extends PagedSearchBloc<Product> {
  final ProductsDataSource _dataSource;

  ProductsListBloc(
    this._dataSource,
    InventoryChangeNotifier changes, {
    int? initialCategoryId,
  }) : _categoryId = initialCategoryId,
       super(
         refreshOn: changes.where({
           InventoryChange.product,
           InventoryChange.category,
         }),
       ) {
    on<SelectProductsCategoryEvent>(_onCategory);
  }

  int? _categoryId;

  int? get categoryId => _categoryId;

  void _onCategory(
    SelectProductsCategoryEvent event,
    Emitter<PagedState<Product>> emit,
  ) {
    if (event.categoryId == _categoryId) return;
    _categoryId = event.categoryId;
    add(const LoadPageEvent());
  }

  @override
  Future<Either<Failure, PaginatedResponse<Product>>> fetch(
    PageParams page,
    String search,
  ) => _dataSource.getProducts(
    page: page,
    search: search,
    categoryId: _categoryId,
  );

  @override
  Object? keyOf(Product item) => item.id;
}
