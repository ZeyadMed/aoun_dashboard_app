import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../core/enum/status.dart';
import '../../../data/sub_accounts_data_source.dart';
import '../../../models/sub_account_change.dart';
import 'sub_account_transfer_form_event.dart';

export 'sub_account_transfer_form_event.dart';

/// `data` بعد النجاح = رسالة السيرفر (لو موجودة).
typedef SubAccountTransferFormState = BaseState<String>;

/// حفظ تحويل بين حسابين فرعيين (إضافة أو تعديل).
class SubAccountTransferFormBloc
    extends Bloc<SaveSubAccountTransferEvent, SubAccountTransferFormState> {
  final SubAccountsDataSource _dataSource;
  final SubAccountChangeNotifier _changes;

  SubAccountTransferFormBloc(this._dataSource, this._changes)
    : super(const BaseState()) {
    on<SaveSubAccountTransferEvent>(_onSave, transformer: droppable());
  }

  Future<void> _onSave(
    SaveSubAccountTransferEvent event,
    Emitter<SubAccountTransferFormState> emit,
  ) async {
    emit(state.copyWith(status: Status.loading));

    final id = event.transferId;
    final result = id == null
        ? await _dataSource.createTransfer(event.request)
        : await _dataSource.updateTransfer(id, event.request);

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (message) {
        _changes.notify(SubAccountChange.transfer);
        emit(state.copyWith(status: Status.success, data: message));
      },
    );
  }
}
