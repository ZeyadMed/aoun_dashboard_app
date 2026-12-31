import '../../../../../../../core/http/either.dart';
import '../../../../../../../core/http/failure.dart';
import '../../../../../../../core/params/params.dart';
import '../../../../../../representatives/presentation/shared/logic/paged_search_bloc.dart';
import '../../../../../data/sub_accounts_data_source.dart';
import '../../../../../models/sub_account_change.dart';
import '../../../../../models/sub_account_model.dart';
import '../../../../../models/sub_account_voucher_model.dart';
import '../../../../shared/sub_account_statements_loader.dart';
import 'sub_accounts_list_event.dart';

export '../../../../../../representatives/presentation/shared/logic/paged_search_bloc.dart';
export 'sub_accounts_list_event.dart';

/// ليستة الحسابات الفرعية: بحث (400ms)، وفلتر المالك، والترتيب، وتحميل
/// صفحات. بتتحدّث لوحدها مع أي تغيير في الموديول.
///
/// بيستخدمها كمان شيت اختيار الحساب في فورم التحويل.
class SubAccountsListBloc extends PagedSearchBloc<SubAccount> {
  final SubAccountsDataSource _dataSource;

  SubAccountsFilter _filter = const SubAccountsFilter();

  SubAccountsListBloc(this._dataSource, SubAccountChangeNotifier changes)
    : super(refreshOn: changes.changes) {
    on<FilterSubAccountsEvent>((event, emit) {
      if (event.filter == _filter) return;
      _filter = event.filter;
      add(const LoadPageEvent());
    });
  }

  SubAccountsFilter get filter => _filter;

  @override
  Future<Either<Failure, PaginatedResponse<SubAccount>>> fetch(
    PageParams page,
    String search,
  ) => _dataSource.getSubAccounts(page: page, search: search, filter: _filter);

  /// كشوف كل الحسابات بالبحث والفلتر الحاليين — لملف المشاركة.
  Future<Either<Failure, List<SubAccountStatement>>> fetchStatements() async {
    final filter = _filter;
    final search = this.search;
    final result = await fetchAllPages<SubAccount>(
      (page) =>
          _dataSource.getSubAccounts(page: page, search: search, filter: filter),
    );
    return result.fold(
      (failure) async => Left(failure),
      (accounts) => fetchSubAccountStatements(_dataSource, accounts),
    );
  }

  @override
  Object? keyOf(SubAccount item) => item.id;
}
