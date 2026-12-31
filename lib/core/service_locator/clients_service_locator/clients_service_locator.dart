import 'package:aoun_dashboard_app/features/clients/models/client_change.dart';
import 'package:aoun_dashboard_app/features/clients/presentation/screens/blacklist/data/blacklist_data_source.dart';
import 'package:aoun_dashboard_app/features/clients/presentation/screens/blacklist/presentation/logic/blacklist_bloc.dart';
import 'package:aoun_dashboard_app/features/clients/presentation/screens/client_details/data/client_details_data_source.dart';
import 'package:aoun_dashboard_app/features/clients/presentation/screens/client_details/presentation/logic/client_actions_bloc.dart';
import 'package:aoun_dashboard_app/features/clients/presentation/screens/client_details/presentation/logic/client_collect_bloc.dart';
import 'package:aoun_dashboard_app/features/clients/presentation/screens/client_details/presentation/logic/client_contracts_bloc.dart';
import 'package:aoun_dashboard_app/features/clients/presentation/screens/client_details/presentation/logic/client_details_bloc.dart';
import 'package:aoun_dashboard_app/features/clients/presentation/screens/client_details/presentation/logic/client_statement_bloc.dart';
import 'package:aoun_dashboard_app/features/clients/presentation/screens/client_form/data/client_form_data_source.dart';
import 'package:aoun_dashboard_app/features/clients/presentation/screens/client_form/presentation/logic/client_form_bloc.dart';
import 'package:aoun_dashboard_app/features/clients/presentation/screens/clients_list/data/clients_list_data_source.dart';
import 'package:aoun_dashboard_app/features/clients/presentation/screens/clients_list/presentation/logic/clients_list_bloc.dart';
import 'package:aoun_dashboard_app/features/clients/presentation/shared/reminder/client_reminders_bloc.dart';
import 'package:get_it/get_it.dart';

/// موديول العملاء.
///
/// DataSource → `registerLazySingleton`، Bloc → `registerFactory`
/// (كل شاشة تاخد instance جديد).
class ClientsServiceLocator {
  static Future<void> execute({required GetIt getIt}) async {
    // ─── Shared ───────────────────────────────────────────────
    // قناة التغييرات بين الشاشات — لازم instance واحد للموديول كله.
    getIt.registerLazySingleton<ClientsChangeNotifier>(
      () => ClientsChangeNotifier(),
    );

    // ─── Data sources ─────────────────────────────────────────
    getIt.registerLazySingleton<ClientsListDataSource>(
      () => ClientsListDataSourceImpl(getIt()),
    );
    getIt.registerLazySingleton<BlacklistDataSource>(
      () => BlacklistDataSourceImpl(getIt()),
    );
    getIt.registerLazySingleton<ClientDetailsDataSource>(
      () => ClientDetailsDataSourceImpl(getIt()),
    );
    getIt.registerLazySingleton<ClientFormDataSource>(
      () => ClientFormDataSourceImpl(getIt()),
    );

    // ─── Blocs ────────────────────────────────────────────────
    getIt.registerFactory<ClientsListBloc>(
      () => ClientsListBloc(getIt(), getIt()),
    );
    getIt.registerFactory<BlacklistBloc>(() => BlacklistBloc(getIt()));
    getIt.registerFactory<ClientDetailsBloc>(
      () => ClientDetailsBloc(getIt(), getIt()),
    );
    getIt.registerFactory<ClientContractsBloc>(
      () => ClientContractsBloc(getIt()),
    );
    getIt.registerFactory<ClientStatementBloc>(
      () => ClientStatementBloc(getIt()),
    );
    getIt.registerFactory<ClientActionsBloc>(
      () => ClientActionsBloc(getIt(), getIt()),
    );
    getIt.registerFactory<ClientCollectBloc>(
      () => ClientCollectBloc(getIt()),
    );
    getIt.registerFactory<ClientRemindersBloc>(
      () => ClientRemindersBloc(getIt()),
    );
    getIt.registerFactory<ClientFormBloc>(
      () => ClientFormBloc(getIt(), getIt()),
    );
  }
}
