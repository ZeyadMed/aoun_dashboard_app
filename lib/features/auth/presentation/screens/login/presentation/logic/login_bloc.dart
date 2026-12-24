import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/session/session_manager.dart';
import '../../../../../data/auth_data_source.dart';
import '../../../../../models/auth_session.dart';
import 'login_event.dart';

export 'login_event.dart';

/// تسجيل الدخول بالإيميل وكلمة المرور.
///
/// لما ينجح بيبدأ الجلسة في [SessionManager] (التوكنات في الـ secure
/// storage والصلاحيات في `PermissionsService`) قبل ما يعمل emit للنجاح،
/// فالـ listener بيلاقي كل حاجة جاهزة لما يودّي للرئيسية.
class LoginBloc extends Bloc<LoginEvent, BaseState<AuthSession>> {
  final AuthDataSource _dataSource;
  final SessionManager _sessions;

  LoginBloc(this._dataSource, this._sessions) : super(const BaseState()) {
    on<LoginEvent>(_onLogin, transformer: droppable());
  }

  FutureOr<void> _onLogin(
    LoginEvent event,
    Emitter<BaseState<AuthSession>> emit,
  ) async {
    emit(state.copyWith(status: Status.loading));

    final result = await _dataSource.login(
      email: event.email,
      password: event.password,
      rememberMe: event.rememberMe,
    );

    await result.fold(
      (failure) async => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (session) async {
        await _sessions.start(session, remember: event.rememberMe);
        emit(BaseState(status: Status.success, data: session));
      },
    );
  }
}
