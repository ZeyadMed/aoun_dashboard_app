import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../core/enum/status.dart';
import '../../../../contracts/data/contract_lookups_data_source.dart';
import '../../../../treasury/models/treasury_change.dart';
import '../../../data/suppliers_data_source.dart';
import '../../../models/supplier_change.dart';
import 'supplier_actions_event.dart';

export 'supplier_actions_event.dart';

typedef SupplierActionsState = BaseState<SupplierAction>;

/// حذف مورد، وحذف دفعة مباشرة.
///
/// - `data`: الأكشن الحالي أو آخر أكشن خلص.
/// - `metadata['message']`: رسالة السيرفر بعد النجاح.
class SupplierActionsBloc
    extends Bloc<SupplierActionsEvent, SupplierActionsState> {
  final SuppliersDataSource _dataSource;
  final ContractLookupsDataSource _lookups;
  final SupplierChangeNotifier _changes;
  final TreasuryChangeNotifier _treasuryChanges;

  SupplierActionsBloc(
    this._dataSource,
    this._lookups,
    this._changes,
    this._treasuryChanges,
  ) : super(const BaseState()) {
    on<SupplierActionsEvent>(_onAction, transformer: droppable());
  }

  bool get isBusy => state.status == Status.loading;

  Future<void> _onAction(
    SupplierActionsEvent event,
    Emitter<SupplierActionsState> emit,
  ) async {
    emit(
      state.copyWith(
        status: Status.loading,
        data: event.action,
        metadata: const {},
      ),
    );

    final result = switch (event) {
      DeleteSupplierEvent() => await _dataSource.deleteSupplier(
        event.supplierId,
      ),
      DeleteSupplierPaymentEvent() => await _dataSource.deletePayment(
        event.supplierId,
        event.voucherId,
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
      (message) {
        if (event is DeleteSupplierEvent) {
          _lookups.suppliers(refresh: true).ignore();
          _changes.notify(SupplierChange.supplier);
        } else {
          _changes.notify(SupplierChange.payment);
          _treasuryChanges.notify(TreasuryChange.voucher);
        }
        emit(
          state.copyWith(
            status: Status.success,
            metadata: {'message': ?message},
          ),
        );
      },
    );
  }
}
