import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../core/enum/status.dart';
import '../../../../treasury/models/treasury_change.dart';
import '../../../data/sub_accounts_data_source.dart';
import '../../../models/sub_account_change.dart';
import 'sub_account_actions_event.dart';

export 'sub_account_actions_event.dart';

typedef SubAccountActionsState = BaseState<SubAccountAction>;

/// حذف حساب، أو سند، أو تحويل.
///
/// - `data`: الأكشن الحالي أو آخر أكشن خلص.
/// - `metadata['message']`: رسالة السيرفر بعد النجاح.
class SubAccountActionsBloc
    extends Bloc<SubAccountActionsEvent, SubAccountActionsState> {
  final SubAccountsDataSource _dataSource;
  final SubAccountChangeNotifier _changes;
  final TreasuryChangeNotifier _treasuryChanges;

  SubAccountActionsBloc(this._dataSource, this._changes, this._treasuryChanges)
    : super(const BaseState()) {
    on<SubAccountActionsEvent>(_onAction, transformer: droppable());
  }

  bool get isBusy => state.status == Status.loading;

  Future<void> _onAction(
    SubAccountActionsEvent event,
    Emitter<SubAccountActionsState> emit,
  ) async {
    emit(
      state.copyWith(
        status: Status.loading,
        data: event.action,
        metadata: const {},
      ),
    );

    final result = switch (event) {
      DeleteSubAccountEvent() => await _dataSource.deleteSubAccount(event.id),
      DeleteSubAccountVoucherEvent() => await _dataSource.deleteVoucher(
        event.id,
      ),
      DeleteSubAccountTransferEvent() => await _dataSource.deleteTransfer(
        event.id,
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
        switch (event) {
          case DeleteSubAccountEvent():
            _changes.notify(SubAccountChange.account);
          case DeleteSubAccountVoucherEvent():
            _changes.notify(SubAccountChange.voucher);
            _treasuryChanges.notify(TreasuryChange.voucher);
          case DeleteSubAccountTransferEvent():
            _changes.notify(SubAccountChange.transfer);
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
