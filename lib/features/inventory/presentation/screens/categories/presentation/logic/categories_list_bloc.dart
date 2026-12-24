import '../../../../../../../core/http/either.dart';
import '../../../../../../../core/http/failure.dart';
import '../../../../../../../core/params/params.dart';
import '../../../../../../representatives/presentation/shared/logic/paged_search_bloc.dart';
import '../../../../../data/products_data_source.dart';
import '../../../../../models/category_model.dart';
import '../../../../../models/inventory_change.dart';

export '../../../../../../representatives/presentation/shared/logic/paged_search_bloc.dart';

/// ليستة التصنيفات (بحث + صفحات)، الترتيب بالاسم. بتتحدّث لوحدها بعد أي
/// إضافة/تعديل/حذف.
class CategoriesListBloc extends PagedSearchBloc<ProductCategory> {
  final ProductsDataSource _dataSource;

  CategoriesListBloc(this._dataSource, InventoryChangeNotifier changes)
    : super(refreshOn: changes.where({InventoryChange.category}));

  @override
  Future<Either<Failure, PaginatedResponse<ProductCategory>>> fetch(
    PageParams page,
    String search,
  ) => _dataSource.getCategories(page: page, search: search);

  @override
  Object? keyOf(ProductCategory item) => item.id;
}
