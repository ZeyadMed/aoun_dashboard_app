import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../core/enum/status.dart';
import '../../../../treasury/models/treasury_change.dart';
import '../../../data/suppliers_data_source.dart';
import '../../../models/purchase_invoice_request.dart';
import '../../../models/supplier_change.dart';
import 'supplier_payment_event.dart';

export 'supplier_payment_event.dart';

typedef SupplierPaymentState = BaseState<SupplierPaymentResult>;

/// الدفعة المباشرة للمورد (إضافة أو تعديل). `data` بعد النجاح = الإيصال
/// ("المستحق قبل ← بعد").
class SupplierPaymentBloc
    extends Bloc<SaveSupplierPaymentEvent, SupplierPaymentState> {
  final SuppliersDataSource _dataSource;
  final SupplierChangeNotifier _changes;
  final TreasuryChangeNotifier _treasuryChanges;

  SupplierPaymentBloc(this._dataSource, this._changes, this._treasuryChanges)
    : super(const BaseState()) {
    // `droppable`: الضغطة التانية أثناء الحفظ بتتجاهل — من غيرها الدفعة
    // كانت ممكن تتسجّل مرتين.
    on<SaveSupplierPaymentEvent>(_onSave, transformer: droppable());
  }

  Future<void> _onSave(
    SaveSupplierPaymentEvent event,
    Emitter<SupplierPaymentState> emit,
  ) async {
    emit(state.copyWith(status: Status.loading));

    final voucherId = event.voucherId;
    final result = voucherId == null
        ? await _dataSource.createPayment(event.supplierId, event.request)
        : await _dataSource.updatePayment(
            event.supplierId,
            voucherId,
            event.request,
          );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (receipt) {
        _changes.notify(SupplierChange.payment);
        _treasuryChanges.notify(TreasuryChange.voucher);
        emit(state.copyWith(status: Status.success, data: receipt));
      },
    );
  }
}
