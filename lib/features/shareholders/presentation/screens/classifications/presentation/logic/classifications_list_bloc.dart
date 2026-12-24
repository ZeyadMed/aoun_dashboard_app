import '../../../../../../../core/http/either.dart';
import '../../../../../../../core/http/failure.dart';
import '../../../../../../../core/params/params.dart';
import '../../../../../../representatives/presentation/shared/logic/paged_search_bloc.dart';
import '../../../../../../treasury/models/voucher_model.dart';
import '../../../../../data/capital_classifications_data_source.dart';
import '../../../../../models/shareholder_change.dart';

export '../../../../../../representatives/presentation/shared/logic/paged_search_bloc.dart'
    show LoadPageEvent, LoadMorePageEvent, SearchPageEvent, PagedState;

/// قائمة تصنيفات رأس المال (بحث + صفحات). عدد العمليات بيتغيّر مع
/// الإيداع/السحب، فبتتحدّث بعد أي عملية.
class ClassificationsListBloc extends PagedSearchBloc<CapitalClassification> {
  final CapitalClassificationsDataSource _dataSource;

  ClassificationsListBloc(this._dataSource, ShareholderChangeNotifier changes)
    : super(refreshOn: changes.changes);

  @override
  Future<Either<Failure, PaginatedResponse<CapitalClassification>>> fetch(
    PageParams page,
    String search,
  ) => _dataSource.getClassifications(page: page, search: search);

  @override
  Object? keyOf(CapitalClassification item) => item.id;
}
