import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../data/purchase_invoices_data_source.dart';
import '../../../../../models/purchase_invoice_model.dart';
import '../../../../../models/supplier_change.dart';
import 'purchase_invoice_details_event.dart';

export 'purchase_invoice_details_event.dart';

typedef PurchaseInvoiceDetailsState = BaseState<PurchaseInvoiceDetails>;

/// تفاصيل فاتورة شراء — بتتحمّل تاني لوحدها بعد أي تغيير في الموديول
/// (تأكيد، دفعة، تعديل).
///
/// بتتستخدم كمان في فورم التعديل لو الفاتورة متبعتتش في `extra`.
class PurchaseInvoiceDetailsBloc
    extends Bloc<LoadPurchaseInvoiceDetailsEvent, PurchaseInvoiceDetailsState> {
  final PurchaseInvoicesDataSource _dataSource;
  final int invoiceId;
  StreamSubscription<SupplierChange>? _changesSub;

  PurchaseInvoiceDetailsBloc(
    this._dataSource,
    SupplierChangeNotifier changes, {
    required this.invoiceId,
    PurchaseInvoiceDetails? initial,
  }) : super(
         initial == null
             ? const BaseState()
             : BaseState(status: Status.success, data: initial),
       ) {
    on<LoadPurchaseInvoiceDetailsEvent>(_onLoad, transformer: restartable());
    _changesSub = changes.changes.listen(
      (_) => add(const LoadPurchaseInvoiceDetailsEvent(silent: true)),
    );
  }

  Future<void> _onLoad(
    LoadPurchaseInvoiceDetailsEvent event,
    Emitter<PurchaseInvoiceDetailsState> emit,
  ) async {
    emit(
      event.silent
          ? state.copyWith(status: Status.loading)
          : const BaseState(status: Status.loading),
    );

    final result = await _dataSource.getInvoice(invoiceId);

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (details) => emit(state.copyWith(status: Status.success, data: details)),
    );
  }

  @override
  Future<void> close() async {
    await _changesSub?.cancel();
    return super.close();
  }
}
