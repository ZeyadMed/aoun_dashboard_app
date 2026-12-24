import 'package:aoun_dashboard_app/core/session/session_manager.dart';
import 'package:aoun_dashboard_app/features/app_users/data/app_users_data_source.dart';
import 'package:aoun_dashboard_app/features/app_users/models/app_user_model.dart';
import 'package:aoun_dashboard_app/features/app_users/presentation/screens/app_user_form/presentation/logic/app_user_form_bloc.dart';
import 'package:aoun_dashboard_app/features/app_users/presentation/screens/app_users_list/presentation/logic/app_user_actions_bloc.dart';
import 'package:aoun_dashboard_app/features/app_users/presentation/screens/app_users_list/presentation/logic/app_users_bloc.dart';
import 'package:aoun_dashboard_app/features/app_users/presentation/shared/logic/app_roles_bloc.dart';
import 'package:get_it/get_it.dart';

/// موديول المستخدمين (حسابات الدخول). محتاج `RepresentativesServiceLocator`
/// قبله (الليستة بتتحدّث مع أي تغيير في المناديب).
class AppUsersServiceLocator {
  static Future<void> execute({required GetIt getIt}) async {
    getIt.registerLazySingleton<AppUsersChangeNotifier>(
      () => AppUsersChangeNotifier(),
    );

    getIt.registerLazySingleton<AppUsersDataSource>(
      () => AppUsersDataSourceImpl(getIt()),
    );
    getIt<SessionManager>().userChanges.listen(
          (_) => getIt<AppUsersDataSource>().clearCache(),
        );

    getIt.registerFactory<AppUsersBloc>(
      () => AppUsersBloc(getIt(), getIt(), getIt()),
    );
    getIt.registerFactory<AppUserActionsBloc>(
      () => AppUserActionsBloc(getIt(), getIt()),
    );
    getIt.registerFactory<AppUserFormBloc>(
      () => AppUserFormBloc(getIt(), getIt()),
    );
    getIt.registerFactory<AppRolesBloc>(() => AppRolesBloc(getIt()));
  }
}
