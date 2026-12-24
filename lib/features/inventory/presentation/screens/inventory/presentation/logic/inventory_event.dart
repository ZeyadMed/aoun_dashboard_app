import '../../../../../../representatives/presentation/shared/logic/paged_search_bloc.dart';
import '../../../../../models/inventory_model.dart';

export '../../../../../../representatives/presentation/shared/logic/paged_search_bloc.dart';

/// فلتر المخزن أو الكمية اتغيّر — الليستة والإجماليات بيتحمّلوا من الأول.
class ChangeInventoryFilterEvent extends PagedSearchEvent {
  final InventoryFilter filter;

  const ChangeInventoryFilterEvent(this.filter);

  @override
  List<Object?> get props => [filter];
}
