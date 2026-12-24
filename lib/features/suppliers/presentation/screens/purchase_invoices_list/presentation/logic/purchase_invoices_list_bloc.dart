import '../../../../../../../core/http/either.dart';
import '../../../../../../../core/http/failure.dart';
import '../../../../../../../core/params/params.dart';
import '../../../../../../representatives/presentation/shared/logic/paged_search_bloc.dart';
import '../../../../../data/purchase_invoices_data_source.dart';
import '../../../../../models/purchase_invoice_model.dart';
import '../../../../../models/supplier_change.dart';
import 'purchase_invoices_list_event.dart';

export '../../../../../../representatives/presentation/shared/logic/paged_search_bloc.dart';
export 'purchase_invoices_list_event.dart';

/// ليستة فواتير الشراء: بحث برقم الفاتورة أو اسم المورد، وفلاتر الحالة
/// والمورد والمندوب.
class PurchaseInvoicesListBloc
    extends PagedSearchBloc<PurchaseInvoiceListItem> {
  final PurchaseInvoicesDataSource _dataSource;

  PurchaseInvoicesListBloc(this._dataSource, SupplierChangeNotifier changes)
    : super(refreshOn: changes.changes) {
    on<ChangePurchaseInvoicesFilterEvent>((event, _) {
      if (event.filter == _filter) return;
      _filter = event.filter;
      add(const LoadPageEvent());
    });
  }

  PurchaseInvoicesFilter _filter = const PurchaseInvoicesFilter();

  PurchaseInvoicesFilter get filter => _filter;

  @override
  Future<Either<Failure, PaginatedResponse<PurchaseInvoiceListItem>>> fetch(
    PageParams page,
    String search,
  ) => _dataSource.getInvoices(page: page, search: search, filter: _filter);

  @override
  Object? keyOf(PurchaseInvoiceListItem item) => item.id;
}
