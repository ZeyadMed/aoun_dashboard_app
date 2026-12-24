import 'package:aoun_dashboard_app/features/treasury/data/finance_data_source.dart';
import 'package:aoun_dashboard_app/features/treasury/data/treasuries_data_source.dart';
import 'package:aoun_dashboard_app/features/treasury/data/treasury_reports_data_source.dart';
import 'package:aoun_dashboard_app/features/treasury/data/vouchers_data_source.dart';
import 'package:aoun_dashboard_app/features/treasury/models/treasury_change.dart';
import 'package:aoun_dashboard_app/features/treasury/presentation/shared/logic/treasuries_bloc.dart';
import 'package:aoun_dashboard_app/features/treasury/presentation/shared/logic/treasury_actions_bloc.dart';
import 'package:aoun_dashboard_app/features/treasury/presentation/screens/finance/presentation/logic/finance_list_bloc.dart';
import 'package:aoun_dashboard_app/features/treasury/presentation/shared/operations/logic/treasury_operations_bloc.dart';
import 'package:aoun_dashboard_app/features/treasury/presentation/shared/transfers/logic/treasury_transfers_bloc.dart';
import 'package:aoun_dashboard_app/features/treasury/presentation/screens/treasury_details/presentation/logic/treasury_details_bloc.dart';
import 'package:aoun_dashboard_app/features/treasury/presentation/screens/financial_separation/presentation/logic/financial_separation_bloc.dart';
import 'package:aoun_dashboard_app/features/treasury/presentation/screens/monthly_profits/presentation/logic/monthly_profits_bloc.dart';
import 'package:aoun_dashboard_app/features/treasury/presentation/screens/vouchers_list/presentation/logic/vouchers_bloc.dart';
import 'package:aoun_dashboard_app/features/treasury/presentation/shared/vouchers/logic/voucher_details_bloc.dart';
import 'package:aoun_dashboard_app/features/treasury/presentation/shared/vouchers/logic/voucher_party_search_bloc.dart';
import 'package:aoun_dashboard_app/features/treasury/presentation/screens/voucher_form/presentation/logic/capital_classifications_bloc.dart';
import 'package:get_it/get_it.dart';

/// موديول الخزن: الخزن والحركات والتحويلات، والسندات، والمصروفات
/// والإيرادات، والأرباح الشهرية، والفصل المالي.
///
/// DataSource → `registerLazySingleton`، Bloc → `registerFactory`.
class TreasuryServiceLocator {
  static Future<void> execute({required GetIt getIt}) async {
    // ─── Shared ───────────────────────────────────────────────
    // قناة التغييرات بين الشاشات — لازم instance واحد للموديول كله.
    getIt.registerLazySingleton<TreasuryChangeNotifier>(
      () => TreasuryChangeNotifier(),
    );

    // ─── Data sources ─────────────────────────────────────────
    getIt.registerLazySingleton<TreasuriesDataSource>(
      () => TreasuriesDataSourceImpl(getIt()),
    );
    getIt.registerLazySingleton<VouchersDataSource>(
      () => VouchersDataSourceImpl(getIt()),
    );
    getIt.registerLazySingleton<FinanceDataSource>(
      () => FinanceDataSourceImpl(getIt()),
    );
    getIt.registerLazySingleton<TreasuryReportsDataSource>(
      () => TreasuryReportsDataSourceImpl(getIt()),
    );

    // ─── Blocs ────────────────────────────────────────────────
    getIt.registerFactory<TreasuriesBloc>(
      () => TreasuriesBloc(getIt(), getIt()),
    );
    getIt.registerFactory<TreasuryActionsBloc>(
      () => TreasuryActionsBloc(getIt(), getIt(), getIt(), getIt()),
    );
    getIt.registerFactory<FinanceListBloc>(
      () => FinanceListBloc(getIt(), getIt()),
    );
    getIt.registerFactory<TreasuryOperationsBloc>(
      () => TreasuryOperationsBloc(getIt(), getIt()),
    );
    getIt.registerFactory<TreasuryTransfersBloc>(
      () => TreasuryTransfersBloc(getIt(), getIt()),
    );
    getIt.registerFactory<TreasuryDetailsBloc>(
      () => TreasuryDetailsBloc(getIt(), getIt()),
    );
    getIt.registerFactory<MonthlyProfitsBloc>(
      () => MonthlyProfitsBloc(getIt(), getIt()),
    );
    getIt.registerFactory<FinancialSeparationBloc>(
      () => FinancialSeparationBloc(getIt(), getIt()),
    );
    getIt.registerFactory<VouchersBloc>(() => VouchersBloc(getIt(), getIt()));
    getIt.registerFactory<VoucherDetailsBloc>(
      () => VoucherDetailsBloc(getIt(), getIt()),
    );
    getIt.registerFactory<VoucherPartySearchBloc>(
      () => VoucherPartySearchBloc(getIt()),
    );
    getIt.registerFactory<CapitalClassificationsBloc>(
      () => CapitalClassificationsBloc(getIt()),
    );
  }
}
