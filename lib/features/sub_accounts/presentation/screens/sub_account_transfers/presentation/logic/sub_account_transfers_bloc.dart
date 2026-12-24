import '../../../../../../../core/http/either.dart';
import '../../../../../../../core/http/failure.dart';
import '../../../../../../../core/params/params.dart';
import '../../../../../../representatives/presentation/shared/logic/paged_search_bloc.dart';
import '../../../../../data/sub_accounts_data_source.dart';
import '../../../../../models/sub_account_change.dart';
import '../../../../../models/sub_account_transfer_model.dart';
import 'sub_account_transfers_event.dart';

export '../../../../../../representatives/presentation/shared/logic/paged_search_bloc.dart';
export 'sub_account_transfers_event.dart';

/// التحويلات بين الحسابات الفرعية بالفلاتر الحالية (مفيش `search`).
///
/// المندوب بيشوف أي تحويل فيه طرف واحد على الأقل من حساباته.
class SubAccountTransfersBloc extends PagedSearchBloc<SubAccountTransfer> {
  final SubAccountsDataSource _dataSource;

  SubAccountTransfersFilter _filter;

  SubAccountTransfersBloc(
    this._dataSource,
    SubAccountChangeNotifier changes, {
    SubAccountTransfersFilter initial = const SubAccountTransfersFilter(),
  }) : _filter = initial,
       super(refreshOn: changes.changes) {
    on<FilterSubAccountTransfersEvent>((event, emit) {
      if (event.filter == _filter) return;
      _filter = event.filter;
      add(const LoadPageEvent());
    });
  }

  SubAccountTransfersFilter get filter => _filter;

  @override
  Future<Either<Failure, PaginatedResponse<SubAccountTransfer>>> fetch(
    PageParams page,
    String search,
  ) => _dataSource.getTransfers(page: page, filter: _filter);

  @override
  Object? keyOf(SubAccountTransfer item) => item.id;
}
