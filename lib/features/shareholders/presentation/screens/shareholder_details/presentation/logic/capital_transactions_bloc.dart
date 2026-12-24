import '../../../../../../../core/http/either.dart';
import '../../../../../../../core/http/failure.dart';
import '../../../../../../../core/params/params.dart';
import '../../../../../../representatives/presentation/shared/logic/paged_search_bloc.dart';
import '../../../../../data/shareholders_data_source.dart';
import '../../../../../models/capital_transaction_model.dart';
import '../../../../../models/shareholder_change.dart';

export '../../../../../../representatives/presentation/shared/logic/paged_search_bloc.dart'
    show LoadPageEvent, LoadMorePageEvent, PagedState;

/// فلتر التصنيف (`null` = الكل).
class FilterCapitalTransactionsEvent extends PagedSearchEvent {
  final int? classificationId;

  const FilterCapitalTransactionsEvent(this.classificationId);

  @override
  List<Object?> get props => [classificationId];
}

/// حركات رأس مال المساهم (الأحدث الأول)، بفلتر التصنيف.
class CapitalTransactionsBloc extends PagedSearchBloc<CapitalTransaction> {
  final ShareholdersDataSource _dataSource;
  final int shareholderId;
  int? _classificationId;

  CapitalTransactionsBloc(
    this._dataSource,
    ShareholderChangeNotifier changes, {
    required this.shareholderId,
  }) : super(refreshOn: changes.figures) {
    on<FilterCapitalTransactionsEvent>((event, emit) {
      if (event.classificationId == _classificationId) return;
      _classificationId = event.classificationId;
      add(const LoadPageEvent());
    });
  }

  int? get classificationId => _classificationId;

  @override
  Future<Either<Failure, PaginatedResponse<CapitalTransaction>>> fetch(
    PageParams page,
    String search,
  ) => _dataSource.getCapitalTransactions(
    shareholderId,
    page: page,
    classificationId: _classificationId,
  );

  @override
  Object? keyOf(CapitalTransaction item) => item.id;
}
