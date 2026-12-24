import '../../../../../../../core/enum/app_enums.dart';
import '../../../../../../../core/http/either.dart';
import '../../../../../../../core/http/failure.dart';
import '../../../../../../../core/params/params.dart';
import '../../../../../../representatives/presentation/shared/logic/paged_search_bloc.dart';
import '../../../../../data/sub_accounts_data_source.dart';
import '../../../../../models/sub_account_change.dart';
import '../../../../../models/sub_account_voucher_model.dart';
import 'sub_account_vouchers_event.dart';

export '../../../../../../representatives/presentation/shared/logic/paged_search_bloc.dart';
export 'sub_account_vouchers_event.dart';

/// كل سندات الحسابات الفرعية: بحث في اسم الحساب أو موبايله، وفلتر النوع.
class SubAccountVouchersBloc extends PagedSearchBloc<SubAccountVoucher> {
  final SubAccountsDataSource _dataSource;

  VoucherType? _type;

  SubAccountVouchersBloc(this._dataSource, SubAccountChangeNotifier changes)
    : super(refreshOn: changes.changes) {
    on<FilterSubAccountVouchersTypeEvent>((event, emit) {
      if (event.type == _type) return;
      _type = event.type;
      add(const LoadPageEvent());
    });
  }

  VoucherType? get type => _type;

  @override
  Future<Either<Failure, PaginatedResponse<SubAccountVoucher>>> fetch(
    PageParams page,
    String search,
  ) => _dataSource.getVouchers(
    page: page,
    search: search,
    filter: SubAccountVouchersFilter(type: _type),
  );

  @override
  Object? keyOf(SubAccountVoucher item) => item.id;
}
