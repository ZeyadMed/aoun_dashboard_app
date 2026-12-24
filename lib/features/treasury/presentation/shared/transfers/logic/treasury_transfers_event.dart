import '../../../../../representatives/presentation/shared/logic/paged_search_bloc.dart';
import '../../../../models/treasury_transfer_model.dart';

/// بيغيّر فلاتر التحويلات وبيحمّل أول صفحة.
class FilterTransfersEvent extends PagedSearchEvent {
  final TransfersFilter filter;

  const FilterTransfersEvent(this.filter);

  @override
  List<Object?> get props => [filter];
}
