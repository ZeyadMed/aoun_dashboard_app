import '../../../../../../representatives/presentation/shared/logic/paged_search_bloc.dart';
import '../../../../../models/sub_account_model.dart';

/// بيغيّر فلتر المالك أو الترتيب وبيحمّل أول صفحة.
class FilterSubAccountsEvent extends PagedSearchEvent {
  final SubAccountsFilter filter;

  const FilterSubAccountsEvent(this.filter);

  @override
  List<Object?> get props => [filter];
}
