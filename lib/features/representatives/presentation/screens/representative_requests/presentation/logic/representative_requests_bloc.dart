import '../../../../../../../core/http/either.dart';
import '../../../../../../../core/http/failure.dart';
import '../../../../../../../core/params/params.dart';
import '../../../../../data/commission_payouts_data_source.dart';
import '../../../../../models/commission_payout_model.dart';
import '../../../../shared/logic/paged_search_bloc.dart';

export 'representative_requests_event.dart';

/// طلبات المناديب — للعرض بس. البحث باسم المندوب.
class RepresentativeRequestsBloc extends PagedSearchBloc<RepresentativeRequest> {
  final CommissionPayoutsDataSource _dataSource;

  RepresentativeRequestsBloc(this._dataSource);

  @override
  Future<Either<Failure, PaginatedResponse<RepresentativeRequest>>> fetch(
    PageParams page,
    String search,
  ) =>
      _dataSource.getRequests(page: page, search: search);

  @override
  Object? keyOf(RepresentativeRequest item) => item.id;
}
