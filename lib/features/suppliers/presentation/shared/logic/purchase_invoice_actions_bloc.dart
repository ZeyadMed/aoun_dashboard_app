import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../core/enum/status.dart';
import '../../../../../core/http/either.dart';
import '../../../../../core/http/failure.dart';
import '../../../../treasury/models/treasury_change.dart';
import '../../../data/purchase_invoices_data_source.dart';
import '../../../models/supplier_change.dart';
import 'purchase_invoice_actions_event.dart';

export 'purchase_invoice_actions_event.dart';

typedef PurchaseInvoiceActionsState = BaseState<PurchaseInvoiceAction>;

/// تأكيد مسودة، ودفعة على فاتورة، وحذف فاتورة.
///
/// بعد النجاح بيبلّغ [SupplierChangeNotifier] و[TreasuryChangeNotifier]،
/// فالتفاصيل والليستات وكشف المورد والخزن بيتحدّثوا لوحدهم.
///
/// - `data`: الأكشن الحالي أو آخر أكشن خلص.
/// - `metadata['result']`: `PurchaseInvoiceDetails` بعد التأكيد أو الدفع.
class PurchaseInvoiceActionsBloc
    extends Bloc<PurchaseInvoiceActionsEvent, PurchaseInvoiceActionsState> {
  final PurchaseInvoicesDataSource _dataSource;
  final SupplierChangeNotifier _changes;
  final TreasuryChangeNotifier _treasuryChanges;

  PurchaseInvoiceActionsBloc(
    this._dataSource,
    this._changes,
    this._treasuryChanges,
  ) : super(const BaseState()) {
    on<PurchaseInvoiceActionsEvent>(_onAction, transformer: droppable());
  }

  bool get isBusy => state.status == Status.loading;

  Future<void> _onAction(
    PurchaseInvoiceActionsEvent event,
    Emitter<PurchaseInvoiceActionsState> emit,
  ) async {
    emit(
      state.copyWith(
        status: Status.loading,
        data: event.action,
        metadata: const {},
      ),
    );

    final Either<Failure, Object?> result = switch (event) {
      ConfirmPurchaseInvoiceEvent() => await _dataSource.confirmDraft(
        event.invoiceId,
        treasuryId: event.treasuryId,
      ),
      PayPurchaseInvoiceEvent() => await _dataSource.payInvoice(
        event.invoiceId,
        event.request,
      ),
      DeletePurchaseInvoiceEvent() => await _dataSource.deleteInvoice(
        event.invoiceId,
      ),
    };

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (value) {
        _changes.notify(SupplierChange.invoice);
        _treasuryChanges.notify(TreasuryChange.voucher);
        emit(
          state.copyWith(status: Status.success, metadata: {'result': value}),
        );
      },
    );
  }
}
