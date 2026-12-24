import 'package:aoun_dashboard_app/features/representatives/data/commission_payouts_data_source.dart';
import 'package:aoun_dashboard_app/features/representatives/data/representatives_data_source.dart';
import 'package:aoun_dashboard_app/features/representatives/models/representative_change.dart';
import 'package:aoun_dashboard_app/features/representatives/presentation/screens/commission_payouts/presentation/logic/commission_payouts_bloc.dart';
import 'package:aoun_dashboard_app/features/representatives/presentation/screens/representative_details/presentation/logic/representative_actions_bloc.dart';
import 'package:aoun_dashboard_app/features/representatives/presentation/screens/representative_details/presentation/logic/representative_details_bloc.dart';
import 'package:aoun_dashboard_app/features/representatives/presentation/screens/representative_form/presentation/logic/representative_form_bloc.dart';
import 'package:aoun_dashboard_app/features/representatives/presentation/screens/representative_requests/presentation/logic/representative_requests_bloc.dart';
import 'package:aoun_dashboard_app/features/representatives/presentation/screens/representative_statement/presentation/logic/representative_statement_bloc.dart';
import 'package:aoun_dashboard_app/features/representatives/presentation/screens/representatives_list/presentation/logic/representatives_list_bloc.dart';
import 'package:aoun_dashboard_app/features/representatives/presentation/shared/logic/commission_payout_actions_bloc.dart';
import 'package:aoun_dashboard_app/features/representatives/presentation/shared/logic/sub_treasuries_bloc.dart';
import 'package:get_it/get_it.dart';

/// موديول المناديب: القائمة والتفاصيل والفورم، والخزن والعمولات، وكشف
/// الحساب، وسجل الصرف، والطلبات.
///
/// DataSource → `registerLazySingleton`، Bloc → `registerFactory`.
class RepresentativesServiceLocator {
  static Future<void> execute({required GetIt getIt}) async {
    // ─── Shared ───────────────────────────────────────────────
    // قناة التغييرات بين الشاشات — لازم instance واحد للموديول كله.
    getIt.registerLazySingleton<RepresentativesChangeNotifier>(
      () => RepresentativesChangeNotifier(),
    );

    // ─── Data sources ─────────────────────────────────────────
    getIt.registerLazySingleton<RepresentativesDataSource>(
      () => RepresentativesDataSourceImpl(getIt()),
    );
    getIt.registerLazySingleton<CommissionPayoutsDataSource>(
      () => CommissionPayoutsDataSourceImpl(getIt()),
    );

    // ─── Blocs ────────────────────────────────────────────────
    getIt.registerFactory<RepresentativesListBloc>(
      () => RepresentativesListBloc(getIt(), getIt()),
    );
    getIt.registerFactory<SubTreasuriesBloc>(
      () => SubTreasuriesBloc(getIt(), getIt()),
    );
    getIt.registerFactory<RepresentativeDetailsBloc>(
      () => RepresentativeDetailsBloc(getIt(), getIt()),
    );
    getIt.registerFactory<RepresentativeActionsBloc>(
      () => RepresentativeActionsBloc(getIt(), getIt()),
    );
    getIt.registerFactory<RepresentativeFormBloc>(
      () => RepresentativeFormBloc(getIt(), getIt()),
    );
    getIt.registerFactory<RepresentativeStatementBloc>(
      () => RepresentativeStatementBloc(getIt(), getIt()),
    );
    getIt.registerFactory<CommissionPayoutActionsBloc>(
      () => CommissionPayoutActionsBloc(getIt(), getIt()),
    );
    getIt.registerFactory<CommissionPayoutsBloc>(
      () => CommissionPayoutsBloc(getIt(), getIt()),
    );
    getIt.registerFactory<RepresentativeRequestsBloc>(
      () => RepresentativeRequestsBloc(getIt()),
    );
  }
}
