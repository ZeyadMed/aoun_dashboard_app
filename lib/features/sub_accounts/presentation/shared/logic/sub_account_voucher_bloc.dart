import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../core/enum/status.dart';
import '../../../../treasury/models/treasury_change.dart';
import '../../../data/sub_accounts_data_source.dart';
import '../../../models/sub_account_change.dart';
import '../../../models/sub_account_voucher_model.dart';
import 'sub_account_voucher_event.dart';

export 'sub_account_voucher_event.dart';

typedef SubAccountVoucherState = BaseState<SubAccountVoucher>;

/// حفظ سند صرف/توريد. `data` بعد النجاح = السند ومعاه
/// `treasuryBalanceAfter`.
///
/// السند بيغيّر رصيد الخزنة كمان، فموديول الخزن بيتبلّغ.
class SubAccountVoucherBloc
    extends Bloc<SaveSubAccountVoucherEvent, SubAccountVoucherState> {
  final SubAccountsDataSource _dataSource;
  final SubAccountChangeNotifier _changes;
  final TreasuryChangeNotifier _treasuryChanges;

  SubAccountVoucherBloc(this._dataSource, this._changes, this._treasuryChanges)
    : super(const BaseState()) {
    // `droppable`: الضغطة التانية أثناء الحفظ بتتجاهل.
    on<SaveSubAccountVoucherEvent>(_onSave, transformer: droppable());
  }

  Future<void> _onSave(
    SaveSubAccountVoucherEvent event,
    Emitter<SubAccountVoucherState> emit,
  ) async {
    emit(state.copyWith(status: Status.loading));

    final voucherId = event.voucherId;
    final result = voucherId == null
        ? await _dataSource.createVoucher(event.subAccountId, event.request)
        : await _dataSource.updateVoucher(voucherId, event.request);

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (voucher) {
        _changes.notify(SubAccountChange.voucher);
        _treasuryChanges.notify(TreasuryChange.voucher);
        emit(state.copyWith(status: Status.success, data: voucher));
      },
    );
  }
}
