import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../data/app_users_data_source.dart';
import '../../../../../models/app_user_model.dart';
import 'app_user_form_event.dart';

export 'app_user_form_event.dart';

typedef AppUserFormState = BaseState<void>;

/// حفظ فورم المستخدم (إضافة أو تعديل). `metadata['isEdit']`.
class AppUserFormBloc extends Bloc<SubmitAppUserFormEvent, AppUserFormState> {
  final AppUsersDataSource _dataSource;
  final AppUsersChangeNotifier _changes;

  AppUserFormBloc(this._dataSource, this._changes) : super(const BaseState()) {
    on<SubmitAppUserFormEvent>(_onSubmit, transformer: droppable());
  }

  Future<void> _onSubmit(
    SubmitAppUserFormEvent event,
    Emitter<AppUserFormState> emit,
  ) async {
    emit(state.copyWith(status: Status.loading));

    final id = event.userId;
    final result = id == null
        ? await _dataSource.createUser(event.request)
        : await _dataSource.updateUser(id, event.request);

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (_) {
        _changes.notify();
        emit(
          state.copyWith(
            status: Status.success,
            metadata: {'isEdit': event.isEdit},
          ),
        );
      },
    );
  }
}
