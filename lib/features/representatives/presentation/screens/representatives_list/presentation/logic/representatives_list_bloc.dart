import '../../../../../../../core/http/either.dart';
import '../../../../../../../core/http/failure.dart';
import '../../../../../../../core/params/params.dart';
import '../../../../../data/representatives_data_source.dart';
import '../../../../../models/representative_change.dart';
import '../../../../../models/representative_model.dart';
import '../../../../shared/logic/paged_search_bloc.dart';

export 'representatives_list_event.dart';

/// ليستة المناديب: بحث بالاسم أو الموبايل (400ms) وتحميل صفحات.
///
/// الرصيد والمستحق في الكروت من `SubTreasuriesBloc` (طلب واحد للكل)،
/// مش من هنا.
class RepresentativesListBloc extends PagedSearchBloc<Representative> {
  final RepresentativesDataSource _dataSource;

  RepresentativesListBloc(
    this._dataSource,
    RepresentativesChangeNotifier changes,
  ) : super(refreshOn: changes.changes);

  @override
  Future<Either<Failure, PaginatedResponse<Representative>>> fetch(
    PageParams page,
    String search,
  ) =>
      _dataSource.getRepresentatives(page: page, search: search);

  @override
  Object? keyOf(Representative item) => item.id;
}
