import '../../../../../../representatives/presentation/shared/logic/paged_search_bloc.dart';
import '../../../../../models/voucher_model.dart';

/// تغيير فلتر النوع أو الترتيب — البحث نفسه بـ `SearchPageEvent`.
class FilterVouchersEvent extends PagedSearchEvent {
  final VouchersFilter filter;

  const FilterVouchersEvent(this.filter);

  @override
  List<Object?> get props => [filter];
}
