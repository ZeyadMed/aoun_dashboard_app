import '../../../../../../core/http/either.dart';
import '../../../../../../core/http/failure.dart';
import '../../../../../../core/params/params.dart';
import '../../../../../representatives/presentation/shared/logic/paged_search_bloc.dart';
import '../../../../data/treasuries_data_source.dart';
import '../../../../models/treasury_change.dart';
import '../../../../models/treasury_transfer_model.dart';
import 'treasury_transfers_event.dart';

export '../../../../../representatives/presentation/shared/logic/paged_search_bloc.dart';
export 'treasury_transfers_event.dart';

/// التحويلات بين الخزن (`treasuries/transfers`) بالفلاتر الحالية.
///
/// بتتحدّث بعد أي تغيير في التحويلات أو الخزن (أسماء الخزن ممكن تتغيّر).
class TreasuryTransfersBloc extends PagedSearchBloc<TreasuryTransfer> {
  final TreasuriesDataSource _dataSource;

  TransfersFilter _filter = const TransfersFilter();

  TreasuryTransfersBloc(this._dataSource, TreasuryChangeNotifier changes)
    : super(
        refreshOn: changes.changes.where(
          (c) => c == TreasuryChange.transfer || c == TreasuryChange.treasury,
        ),
      ) {
    on<FilterTransfersEvent>((event, emit) {
      _filter = event.filter;
      add(const LoadPageEvent());
    });
  }

  TransfersFilter get filter => _filter;

  @override
  Future<Either<Failure, PaginatedResponse<TreasuryTransfer>>> fetch(
    PageParams page,
    String search,
  ) => _dataSource.getTransfers(page: page, filter: _filter);

  @override
  Object? keyOf(TreasuryTransfer item) => item.id;
}
