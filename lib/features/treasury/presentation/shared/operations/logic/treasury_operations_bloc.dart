import '../../../../../../core/http/either.dart';
import '../../../../../../core/http/failure.dart';
import '../../../../../../core/params/params.dart';
import '../../../../../representatives/presentation/shared/logic/paged_search_bloc.dart';
import '../../../../data/treasuries_data_source.dart';
import '../../../../models/treasury_change.dart';
import '../../../../models/treasury_operation_model.dart';
import 'treasury_operations_event.dart';

export '../../../../../representatives/presentation/shared/logic/paged_search_bloc.dart';
export 'treasury_operations_event.dart';

/// حركات الخزن (`treasuries/operations`) — الأحدث الأول، 20 في الصفحة.
///
/// أي عملية في الموديول بتغيّر الحركات أو الأرصدة بعدها، فالليستة بتتحدّث
/// مع كل تغيير في [TreasuryChangeNotifier].
///
/// من غير خزنة محددة السيرفر مش بيرجّع حركات خزنة أرباح الشركة: أي عملية
/// على حساب الشركة ليها حركة هناك وحركة في الخزنة الحقيقية، فكانت بتظهر
/// مرتين.
class TreasuryOperationsBloc extends PagedSearchBloc<TreasuryOperation> {
  final TreasuriesDataSource _dataSource;

  int? _treasuryId;

  TreasuryOperationsBloc(this._dataSource, TreasuryChangeNotifier changes)
    : super(refreshOn: changes.changes) {
    on<ScopeOperationsEvent>((event, emit) {
      _treasuryId = event.treasuryId;
      add(const LoadPageEvent());
    });
  }

  int? get treasuryId => _treasuryId;

  @override
  Future<Either<Failure, PaginatedResponse<TreasuryOperation>>> fetch(
    PageParams page,
    String search,
  ) => _dataSource.getOperations(page: page, treasuryId: _treasuryId);

  @override
  Object? keyOf(TreasuryOperation item) => item.id;
}
