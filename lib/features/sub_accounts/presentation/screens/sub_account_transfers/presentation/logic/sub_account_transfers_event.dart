import '../../../../../../representatives/presentation/shared/logic/paged_search_bloc.dart';
import '../../../../../models/sub_account_transfer_model.dart';

/// بيغيّر فلاتر التحويلات وبيحمّل أول صفحة.
class FilterSubAccountTransfersEvent extends PagedSearchEvent {
  final SubAccountTransfersFilter filter;

  const FilterSubAccountTransfersEvent(this.filter);

  @override
  List<Object?> get props => [filter];
}
