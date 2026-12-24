import 'package:aoun_dashboard_app/features/auth/data/auth_data_source.dart';
import 'package:aoun_dashboard_app/features/auth/presentation/screens/login/presentation/logic/login_bloc.dart';
import 'package:aoun_dashboard_app/features/auth/presentation/shared/logic/impersonation_bloc.dart';
import 'package:aoun_dashboard_app/features/auth/presentation/shared/logic/logout_bloc.dart';
import 'package:aoun_dashboard_app/features/splash/logic/splash_bloc.dart';
import 'package:get_it/get_it.dart';

/// موديول الـ auth بتاع الداشبورد: الدخول، والـ splash، والخروج، والدخول
/// بحساب مندوب.
///
/// `SessionStorage` و`SessionManager` و`AuthInterceptor` متسجّلين في
/// `SharedServiceLocator` لأن الـ Dio محتاجهم.
class AuthServiceLocator {
  static Future<void> execute({required GetIt getIt}) async {
    getIt.registerLazySingleton<AuthDataSource>(
      () => AuthDataSourceImpl(getIt()),
    );

    getIt.registerFactory<LoginBloc>(() => LoginBloc(getIt(), getIt()));
    getIt.registerFactory<SplashBloc>(() => SplashBloc(getIt(), getIt()));
    getIt.registerFactory<LogoutBloc>(() => LogoutBloc(getIt(), getIt()));
    getIt.registerFactory<ImpersonationBloc>(
      () => ImpersonationBloc(getIt(), getIt()),
    );
  }
}
