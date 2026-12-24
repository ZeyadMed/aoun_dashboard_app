import '../../../../../../../core/enum/app_enums.dart';
import '../../../../../../representatives/presentation/shared/logic/paged_search_bloc.dart';

/// بيغيّر فلتر النوع (`null` = الكل) وبيحمّل أول صفحة.
class FilterSubAccountVouchersTypeEvent extends PagedSearchEvent {
  final VoucherType? type;

  const FilterSubAccountVouchersTypeEvent(this.type);

  @override
  List<Object?> get props => [type];
}
