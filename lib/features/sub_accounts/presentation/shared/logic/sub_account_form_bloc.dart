import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../core/enum/status.dart';
import '../../../data/sub_accounts_data_source.dart';
import '../../../models/sub_account_change.dart';
import '../../../models/sub_account_model.dart';
import 'sub_account_form_event.dart';

export 'sub_account_form_event.dart';

typedef SubAccountFormState = BaseState<SubAccount>;

/// حفظ حساب فرعي (إضافة أو تعديل). `data` بعد النجاح = الحساب زي ما
/// السيرفر رجّعه.
class SubAccountFormBloc
    extends Bloc<SaveSubAccountEvent, SubAccountFormState> {
  final SubAccountsDataSource _dataSource;
  final SubAccountChangeNotifier _changes;

  SubAccountFormBloc(this._dataSource, this._changes)
    : super(const BaseState()) {
    on<SaveSubAccountEvent>(_onSave, transformer: droppable());
  }

  Future<void> _onSave(
    SaveSubAccountEvent event,
    Emitter<SubAccountFormState> emit,
  ) async {
    emit(state.copyWith(status: Status.loading));

    final id = event.subAccountId;
    final result = id == null
        ? await _dataSource.createSubAccount(event.request)
        : await _dataSource.updateSubAccount(id, event.request);

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (account) {
        _changes.notify(SubAccountChange.account);
        emit(state.copyWith(status: Status.success, data: account));
      },
    );
  }
}
