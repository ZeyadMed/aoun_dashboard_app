import '../../../../../../representatives/presentation/shared/logic/paged_search_bloc.dart';
import '../../../../../models/purchase_invoice_model.dart';

/// تغيير فلاتر الليستة (الحالة، المورد، المندوب) — بيحمّل أول صفحة تاني.
class ChangePurchaseInvoicesFilterEvent extends PagedSearchEvent {
  final PurchaseInvoicesFilter filter;

  const ChangePurchaseInvoicesFilterEvent(this.filter);

  @override
  List<Object?> get props => [filter];
}
