import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../data/app_users_data_source.dart';
import '../../../../../models/app_user_model.dart';
import 'app_user_actions_event.dart';

export 'app_user_actions_event.dart';

typedef AppUserActionsState = BaseState<String>;

/// حذف مستخدم — منفصل عن [AppUsersBloc] عشان فشل الحذف ميقلبش الليستة
/// لشاشة خطأ. `data` = id المستخدم.
class AppUserActionsBloc extends Bloc<DeleteAppUserEvent, AppUserActionsState> {
  final AppUsersDataSource _dataSource;
  final AppUsersChangeNotifier _changes;

  AppUserActionsBloc(this._dataSource, this._changes)
      : super(const BaseState()) {
    on<DeleteAppUserEvent>(_onDelete, transformer: droppable());
  }

  Future<void> _onDelete(
    DeleteAppUserEvent event,
    Emitter<AppUserActionsState> emit,
  ) async {
    emit(state.copyWith(status: Status.loading, data: event.id));

    final result = await _dataSource.deleteUser(event.id);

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
        emit(state.copyWith(status: Status.success));
      },
    );
  }
}
