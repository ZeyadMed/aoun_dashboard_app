import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/paginated_bloc/exports.dart';
import '../../../core/enum/status.dart';
import '../../../core/session/session_manager.dart';
import '../../auth/data/auth_data_source.dart';
import 'splash_event.dart';

export 'splash_event.dart';

/// الشاشة اللي بعد الـ splash.
enum SplashDestination { login, home }

/// بيقرر يروح فين بعد الـ splash:
///
/// * مفيش جلسة → الدخول.
/// * جلسة impersonation وقتها خلص → بيمسحها ويروح للدخول.
/// * غير كده بينادي `me/permissions` عشان يحدّث الدور والصلاحيات
///   المحفوظة. لو فشل (مفيش نت مثلاً) بيكمّل بالمحفوظ. لو التوكن مش
///   صالح والـ refresh فشل، الـ interceptor بيمسح الجلسة → الدخول.
///
/// [minDuration] عشان الأنيميشن يكمل حتى لو الرد جه بسرعة.
class SplashBloc extends Bloc<SplashStartedEvent, BaseState<SplashDestination>> {
  static const Duration minDuration = Duration(milliseconds: 2400);

  final AuthDataSource _dataSource;
  final SessionManager _sessions;

  SplashBloc(this._dataSource, this._sessions) : super(const BaseState()) {
    on<SplashStartedEvent>(_onStarted, transformer: droppable());
  }

  Future<void> _onStarted(
    SplashStartedEvent event,
    Emitter<BaseState<SplashDestination>> emit,
  ) async {
    emit(state.copyWith(status: Status.loading));

    final results = await Future.wait<Object?>([
      Future<void>.delayed(minDuration),
      _resolve(),
    ]);

    emit(
      BaseState(
        status: Status.success,
        data: results[1]! as SplashDestination,
      ),
    );
  }

  Future<SplashDestination> _resolve() async {
    final session = _sessions.current;
    if (session == null || !session.isValid) return SplashDestination.login;

    if (session.isImpersonationExpired) {
      await _sessions.clear();
      return SplashDestination.login;
    }

    final result = await _dataSource.getMyPermissions();
    await result.fold(
      (_) async {},
      (me) => _sessions.updateProfile(
        userName: me.userName,
        email: me.email,
        role: me.role,
        permissions: me.permissions,
      ),
    );

    return _sessions.isLoggedIn
        ? SplashDestination.home
        : SplashDestination.login;
  }
}
