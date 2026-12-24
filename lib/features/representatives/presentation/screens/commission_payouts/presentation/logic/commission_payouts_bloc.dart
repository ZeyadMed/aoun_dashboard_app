import '../../../../../../../core/http/either.dart';
import '../../../../../../../core/http/failure.dart';
import '../../../../../../../core/params/params.dart';
import '../../../../../data/commission_payouts_data_source.dart';
import '../../../../../models/commission_payout_model.dart';
import '../../../../../models/representative_change.dart';
import '../../../../shared/logic/paged_search_bloc.dart';
import 'commission_payouts_event.dart';

export 'commission_payouts_event.dart';

/// سجل صرف العمولات: بحث باسم المندوب أو موبايله وتحميل صفحات.
///
/// بيتحدّث لوحده بعد أي صرف أو تعديل أو حذف سند.
class CommissionPayoutsBloc extends PagedSearchBloc<CommissionPayout> {
  final CommissionPayoutsDataSource _dataSource;

  /// لو مش `null` السجل مقصور على المندوب ده ([ScopePayoutsEvent]).
  int? _representativeId;
  String _scopeSearch = '';

  CommissionPayoutsBloc(
    this._dataSource,
    RepresentativesChangeNotifier changes,
  ) : super(refreshOn: changes.changes) {
    on<ScopePayoutsEvent>((event, emit) {
      final changed = event.representativeId != _representativeId;
      _representativeId = event.representativeId;
      _scopeSearch = event.phoneNumber;
      if (changed) add(const LoadPageEvent());
    });
  }

  @override
  Future<Either<Failure, PaginatedResponse<CommissionPayout>>> fetch(
    PageParams page,
    String search,
  ) async {
    final repId = _representativeId;
    final result = await _dataSource.getPayouts(
      page: page,
      search: repId == null ? search : _scopeSearch,
    );
    if (repId == null) return result;

    return result.fold(
      (failure) => Left(failure),
      (res) => Right(
        res.copyWith(
          data: res.data.where((p) => p.representativeId == repId).toList(),
        ),
      ),
    );
  }

  @override
  Object? keyOf(CommissionPayout item) => item.id;
}
