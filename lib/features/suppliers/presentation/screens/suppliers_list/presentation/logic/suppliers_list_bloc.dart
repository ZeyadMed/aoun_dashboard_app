import '../../../../../../../core/http/either.dart';
import '../../../../../../../core/http/failure.dart';
import '../../../../../../../core/params/params.dart';
import '../../../../../../representatives/presentation/shared/logic/paged_search_bloc.dart';
import '../../../../../data/suppliers_data_source.dart';
import '../../../../../models/supplier_change.dart';
import '../../../../../models/supplier_model.dart';

export '../../../../../../representatives/presentation/shared/logic/paged_search_bloc.dart';

/// ليستة الموردين: بحث (400ms) وتحميل صفحات، وبتتحدّث لوحدها مع أي
/// تغيير في الموديول.
///
/// [summary] بييجي مع أول صفحة (مجموع كل الموردين مش الصفحة بس)، وبيتحدّث
/// قبل ما الـ state الجديدة تطلع، فأي `BlocBuilder` بيقراه صح.
class SuppliersListBloc extends PagedSearchBloc<SupplierListItem> {
  final SuppliersDataSource _dataSource;

  SuppliersListBloc(this._dataSource, SupplierChangeNotifier changes)
    : super(refreshOn: changes.changes);

  SuppliersSummary? _summary;

  SuppliersSummary? get summary => _summary;

  @override
  Future<Either<Failure, PaginatedResponse<SupplierListItem>>> fetch(
    PageParams page,
    String search,
  ) async {
    final result = await _dataSource.getSuppliers(page: page, search: search);
    return result.fold((failure) => Left(failure), (res) {
      if (page.pageIndex == 1) _summary = res.summary;
      return Right(res.items);
    });
  }

  @override
  Object? keyOf(SupplierListItem item) => item.id;
}
