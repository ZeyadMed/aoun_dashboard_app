import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../../treasury/models/treasury_change.dart';
import '../../../../../data/purchase_invoices_data_source.dart';
import '../../../../../models/purchase_invoice_model.dart';
import '../../../../../models/supplier_change.dart';
import 'purchase_invoice_form_event.dart';

export 'purchase_invoice_form_event.dart';

typedef PurchaseInvoiceFormState = BaseState<PurchaseInvoiceDetails>;

/// حفظ فاتورة الشراء (مخزنية أو مباشرة، إنشاء أو تعديل). `data` بعد
/// النجاح = تفاصيل الفاتورة زي ما السيرفر رجّعها.
class PurchaseInvoiceFormBloc
    extends Bloc<SubmitPurchaseInvoiceEvent, PurchaseInvoiceFormState> {
  final PurchaseInvoicesDataSource _dataSource;
  final SupplierChangeNotifier _changes;
  final TreasuryChangeNotifier _treasuryChanges;

  PurchaseInvoiceFormBloc(
    this._dataSource,
    this._changes,
    this._treasuryChanges,
  ) : super(const BaseState()) {
    // `droppable`: الضغطة التانية أثناء الحفظ متعملش فاتورة تانية.
    on<SubmitPurchaseInvoiceEvent>(_onSubmit, transformer: droppable());
  }

  Future<void> _onSubmit(
    SubmitPurchaseInvoiceEvent event,
    Emitter<PurchaseInvoiceFormState> emit,
  ) async {
    emit(state.copyWith(status: Status.loading));

    final id = event.invoiceId;
    final result = id == null
        ? await _dataSource.createInvoice(event.request)
        : await _dataSource.updateInvoice(id, event.request);

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (details) {
        _changes.notify(SupplierChange.invoice);
        _treasuryChanges.notify(TreasuryChange.voucher);
        emit(state.copyWith(status: Status.success, data: details));
      },
    );
  }
}
