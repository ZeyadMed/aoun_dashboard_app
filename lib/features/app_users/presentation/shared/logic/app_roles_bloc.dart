import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../core/enum/status.dart';
import '../../../data/app_users_data_source.dart';
import '../../../models/app_user_model.dart';
import 'app_roles_event.dart';

export 'app_roles_event.dart';

typedef AppRolesState = BaseState<List<AppRole>>;

/// أدوار المستخدمين (`app-users/roles`) — من الكاش لو اتحمّلت قبل كده.
class AppRolesBloc extends Bloc<LoadAppRolesEvent, AppRolesState> {
  final AppUsersDataSource _dataSource;

  AppRolesBloc(this._dataSource) : super(const BaseState()) {
    on<LoadAppRolesEvent>(_onLoad, transformer: droppable());
  }

  Future<void> _onLoad(
    LoadAppRolesEvent event,
    Emitter<AppRolesState> emit,
  ) async {
    emit(state.copyWith(status: Status.loading));

    final result = await _dataSource.getRoles();

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (roles) => emit(BaseState(status: Status.success, data: roles)),
    );
  }
}
