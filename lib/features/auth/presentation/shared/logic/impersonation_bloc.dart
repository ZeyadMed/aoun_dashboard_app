import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../core/enum/status.dart';
import '../../../../../core/session/session_manager.dart';
import '../../../data/auth_data_source.dart';
import 'impersonation_event.dart';

export 'impersonation_event.dart';

/// الدخول بحساب مندوب (`app-users/{id}/impersonate`).
///
/// بعد النجاح [SessionManager] بيحفظ جلسة الأدمن تحت `original_session`
/// وبيحط جلسة المندوب مكانها. التنقّل للرئيسية (عشان القوايم تتبني
/// بصلاحيات المندوب) في الـ listener. الرجوع من الشريط الثابت.
class ImpersonationBloc extends Bloc<StartImpersonationEvent, BaseState<void>> {
  final AuthDataSource _dataSource;
  final SessionManager _sessions;

  ImpersonationBloc(this._dataSource, this._sessions)
      : super(const BaseState()) {
    on<StartImpersonationEvent>(_onStart, transformer: droppable());
  }

  Future<void> _onStart(
    StartImpersonationEvent event,
    Emitter<BaseState<void>> emit,
  ) async {
    emit(const BaseState(status: Status.loading));

    final result = await _dataSource.impersonate(userId: event.userId);

    await result.fold(
      (failure) async => emit(
        BaseState(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (session) async {
        await _sessions.startImpersonation(
          session,
          displayName: event.displayName,
        );
        emit(const BaseState(status: Status.success));
      },
    );
  }
}
