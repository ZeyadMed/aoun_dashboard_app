import '../../../../../../../core/http/either.dart';
import '../../../../../../../core/http/failure.dart';
import '../../../../../../../core/params/params.dart';
import '../../../../../../representatives/presentation/shared/logic/paged_search_bloc.dart';
import '../../../../../data/shareholders_data_source.dart';
import '../../../../../models/shareholder_change.dart';
import '../../../../../models/shareholder_model.dart';

export '../../../../../../representatives/presentation/shared/logic/paged_search_bloc.dart'
    show LoadPageEvent, LoadMorePageEvent, SearchPageEvent, PagedState;

/// قائمة المساهمين: بحث بالاسم أو الموبايل، وصف الشركة أول عنصر في
/// الصفحة الأولى. بتتحدّث لوحدها بعد أي عملية.
class ShareholdersListBloc extends PagedSearchBloc<Shareholder> {
  final ShareholdersDataSource _dataSource;

  ShareholdersListBloc(this._dataSource, ShareholderChangeNotifier changes)
    : super(refreshOn: changes.figures);

  @override
  Future<Either<Failure, PaginatedResponse<Shareholder>>> fetch(
    PageParams page,
    String search,
  ) => _dataSource.getShareholders(page: page, search: search);

  @override
  Object? keyOf(Shareholder item) => item.id;
}
