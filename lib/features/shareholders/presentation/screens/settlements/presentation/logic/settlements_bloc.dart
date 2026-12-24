import '../../../../../../../core/http/either.dart';
import '../../../../../../../core/http/failure.dart';
import '../../../../../../../core/params/params.dart';
import '../../../../../../representatives/presentation/shared/logic/paged_search_bloc.dart';
import '../../../../../data/shareholder_profits_data_source.dart';
import '../../../../../models/profit_settlement_model.dart';
import '../../../../../models/shareholder_change.dart';

export '../../../../../../representatives/presentation/shared/logic/paged_search_bloc.dart'
    show LoadPageEvent, LoadMorePageEvent, SearchPageEvent, PagedState;

/// سجل التسويات (بحث + صفحات). بيتحدّث بعد أي تسوية جديدة.
class SettlementsBloc extends PagedSearchBloc<SettlementSummary> {
  final ShareholderProfitsDataSource _dataSource;

  SettlementsBloc(this._dataSource, ShareholderChangeNotifier changes)
    : super(
        refreshOn: changes.changes.where((c) => c == ShareholderChange.profit),
      );

  @override
  Future<Either<Failure, PaginatedResponse<SettlementSummary>>> fetch(
    PageParams page,
    String search,
  ) => _dataSource.getSettlements(page: page, search: search);

  @override
  Object? keyOf(SettlementSummary item) => item.id;
}
