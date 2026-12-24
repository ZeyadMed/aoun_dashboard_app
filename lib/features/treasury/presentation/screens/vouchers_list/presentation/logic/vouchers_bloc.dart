import '../../../../../../../core/http/either.dart';
import '../../../../../../../core/http/failure.dart';
import '../../../../../../../core/params/params.dart';
import '../../../../../../representatives/presentation/shared/logic/paged_search_bloc.dart';
import '../../../../../data/vouchers_data_source.dart';
import '../../../../../models/treasury_change.dart';
import '../../../../../models/voucher_model.dart';
import 'vouchers_event.dart';

export '../../../../../../representatives/presentation/shared/logic/paged_search_bloc.dart';
export 'vouchers_event.dart';

/// ليستة السندات (`GET vouchers`) بالبحث وفلتر النوع والترتيب.
///
/// بتتحدّث لوحدها بعد أي عملية في موديول الخزن.
class VouchersBloc extends PagedSearchBloc<Voucher> {
  final VouchersDataSource _dataSource;

  VouchersBloc(this._dataSource, TreasuryChangeNotifier changes)
    : super(refreshOn: changes.changes) {
    on<FilterVouchersEvent>((event, emit) {
      final next = event.filter.copyWith(search: '');
      if (next == _filter) return;
      _filter = next;
      add(const LoadPageEvent());
    });
  }

  /// النوع والترتيب (البحث في `search` بتاع الأساس).
  VouchersFilter _filter = const VouchersFilter();

  VouchersFilter get filter => _filter;

  @override
  Future<Either<Failure, PaginatedResponse<Voucher>>> fetch(
    PageParams page,
    String search,
  ) => _dataSource.getVouchers(
    page: page,
    filter: _filter.copyWith(search: search),
  );

  @override
  Object? keyOf(Voucher item) => item.id;
}
