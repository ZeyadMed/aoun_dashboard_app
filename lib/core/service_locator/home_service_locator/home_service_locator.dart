import 'package:aoun_dashboard_app/features/home/data/home_data_source.dart';
import 'package:aoun_dashboard_app/features/home/presentation/screens/balance_check/data/balance_check_data_source.dart';
import 'package:aoun_dashboard_app/features/home/presentation/screens/balance_check/presentation/logic/balance_check_bloc.dart';
import 'package:aoun_dashboard_app/features/home/presentation/screens/due_installments/presentation/logic/due_installments_bloc.dart';
import 'package:aoun_dashboard_app/features/home/presentation/screens/home/presentation/logic/home_blocs.dart';
import 'package:get_it/get_it.dart';

/// موديول الشاشة الرئيسية وفحص التوازن.
///
/// DataSource → `registerLazySingleton`، Bloc → `registerFactory`. محتاج
/// `ContractsServiceLocator` قبله (الأقسام بتسمع لـ `ContractsChangeNotifier`
/// عشان تتحدّث بعد أي تحصيل).
class HomeServiceLocator {
  static Future<void> execute({required GetIt getIt}) async {
    // ─── Data sources ─────────────────────────────────────────
    getIt.registerLazySingleton<HomeDataSource>(
      () => HomeDataSourceImpl(getIt()),
    );
    getIt.registerLazySingleton<BalanceCheckDataSource>(
      () => BalanceCheckDataSourceImpl(getIt()),
    );

    // ─── Blocs ────────────────────────────────────────────────
    getIt.registerFactory<HomeSummaryBloc>(
      () => HomeSummaryBloc(getIt(), getIt()),
    );
    getIt.registerFactory<HomeProfitsChartBloc>(
      () => HomeProfitsChartBloc(getIt(), getIt()),
    );
    getIt.registerFactory<HomeTopClientsBloc>(
      () => HomeTopClientsBloc(getIt(), getIt()),
    );
    getIt.registerFactory<HomeDueInstallmentsBloc>(
      () => HomeDueInstallmentsBloc(getIt(), getIt()),
    );
    getIt.registerFactory<DueInstallmentsBloc>(
      () => DueInstallmentsBloc(getIt(), getIt()),
    );
    getIt.registerFactory<BalanceCheckBloc>(() => BalanceCheckBloc(getIt()));
  }
}
