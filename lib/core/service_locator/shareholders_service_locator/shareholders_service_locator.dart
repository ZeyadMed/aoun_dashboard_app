import 'package:aoun_dashboard_app/features/shareholders/data/capital_classifications_data_source.dart';
import 'package:aoun_dashboard_app/features/shareholders/data/shareholder_profits_data_source.dart';
import 'package:aoun_dashboard_app/features/shareholders/data/shareholders_data_source.dart';
import 'package:aoun_dashboard_app/features/shareholders/models/profit_settlement_model.dart';
import 'package:aoun_dashboard_app/features/shareholders/models/shareholder_change.dart';
import 'package:aoun_dashboard_app/features/shareholders/models/shareholder_model.dart';
import 'package:aoun_dashboard_app/features/shareholders/presentation/screens/classification_statement/presentation/logic/classification_statement_bloc.dart';
import 'package:aoun_dashboard_app/features/shareholders/presentation/screens/classifications/presentation/logic/classifications_list_bloc.dart';
import 'package:aoun_dashboard_app/features/shareholders/presentation/screens/company_statement/presentation/logic/company_statement_bloc.dart';
import 'package:aoun_dashboard_app/features/shareholders/presentation/screens/profit_distribution/presentation/logic/profit_preview_bloc.dart';
import 'package:aoun_dashboard_app/features/shareholders/presentation/screens/settlement_details/presentation/logic/settlement_details_bloc.dart';
import 'package:aoun_dashboard_app/features/shareholders/presentation/screens/settlements/presentation/logic/settlements_bloc.dart';
import 'package:aoun_dashboard_app/features/shareholders/presentation/screens/shareholder_details/presentation/logic/capital_transactions_bloc.dart';
import 'package:aoun_dashboard_app/features/shareholders/presentation/screens/shareholder_details/presentation/logic/shareholder_details_bloc.dart';
import 'package:aoun_dashboard_app/features/shareholders/presentation/screens/shareholder_details/presentation/logic/shareholder_statement_bloc.dart';
import 'package:aoun_dashboard_app/features/shareholders/presentation/screens/shareholders_list/presentation/logic/shareholders_list_bloc.dart';
import 'package:aoun_dashboard_app/features/shareholders/presentation/screens/shareholders_list/presentation/logic/shareholders_summary_bloc.dart';
import 'package:aoun_dashboard_app/features/shareholders/presentation/shared/logic/capital_treasuries_bloc.dart';
import 'package:aoun_dashboard_app/features/shareholders/presentation/shared/logic/classification_actions_bloc.dart';
import 'package:aoun_dashboard_app/features/shareholders/presentation/shared/logic/profit_actions_bloc.dart';
import 'package:aoun_dashboard_app/features/shareholders/presentation/shared/logic/shareholder_actions_bloc.dart';
import 'package:get_it/get_it.dart';

/// موديول المساهمين والأرباح: المساهمين ورأس المال، وتوزيع الأرباح
/// والتسويات، ورصيد الشركة، وتصنيفات رأس المال.
///
/// محتاج `TreasuryChangeNotifier` و`CapitalClassificationsBloc` من موديول
/// الخزن، فلازم يتسجّل بعده.
class ShareholdersServiceLocator {
  static Future<void> execute({required GetIt getIt}) async {
    // ─── Shared ───────────────────────────────────────────────
    getIt.registerLazySingleton<ShareholderChangeNotifier>(
      () => ShareholderChangeNotifier(),
    );

    // ─── Data sources ─────────────────────────────────────────
    getIt.registerLazySingleton<ShareholdersDataSource>(
      () => ShareholdersDataSourceImpl(getIt()),
    );
    getIt.registerLazySingleton<ShareholderProfitsDataSource>(
      () => ShareholderProfitsDataSourceImpl(getIt()),
    );
    getIt.registerLazySingleton<CapitalClassificationsDataSource>(
      () => CapitalClassificationsDataSourceImpl(getIt()),
    );

    // ─── Shared blocs ─────────────────────────────────────────
    getIt.registerFactory<ShareholderActionsBloc>(
      () => ShareholderActionsBloc(getIt(), getIt(), getIt(), getIt()),
    );
    getIt.registerFactory<ProfitActionsBloc>(
      () => ProfitActionsBloc(getIt(), getIt(), getIt()),
    );
    getIt.registerFactory<ClassificationActionsBloc>(
      () => ClassificationActionsBloc(getIt(), getIt()),
    );
    getIt.registerFactory<CapitalTreasuriesBloc>(
      () => CapitalTreasuriesBloc(getIt()),
    );

    // ─── Screens ──────────────────────────────────────────────
    getIt.registerFactory<ShareholdersSummaryBloc>(
      () => ShareholdersSummaryBloc(getIt(), getIt()),
    );
    getIt.registerFactory<ShareholdersListBloc>(
      () => ShareholdersListBloc(getIt(), getIt()),
    );
    getIt.registerFactoryParam<ShareholderDetailsBloc, int, Shareholder?>(
      (id, initial) => ShareholderDetailsBloc(
        getIt(),
        getIt(),
        shareholderId: id,
        initial: initial,
      ),
    );
    getIt.registerFactoryParam<CapitalTransactionsBloc, int, void>(
      (id, _) => CapitalTransactionsBloc(getIt(), getIt(), shareholderId: id),
    );
    getIt.registerFactoryParam<ShareholderStatementBloc, int, void>(
      (id, _) => ShareholderStatementBloc(getIt(), getIt(), shareholderId: id),
    );
    getIt.registerFactory<ProfitPreviewBloc>(
      () => ProfitPreviewBloc(getIt(), getIt()),
    );
    getIt.registerFactory<SettlementsBloc>(
      () => SettlementsBloc(getIt(), getIt()),
    );
    getIt.registerFactoryParam<SettlementDetailsBloc, int, ProfitSettlement?>(
      (id, initial) =>
          SettlementDetailsBloc(getIt(), settlementId: id, initial: initial),
    );
    getIt.registerFactory<CompanyStatementBloc>(
      () => CompanyStatementBloc(getIt(), getIt()),
    );
    getIt.registerFactory<ClassificationsListBloc>(
      () => ClassificationsListBloc(getIt(), getIt()),
    );
    getIt.registerFactoryParam<ClassificationStatementBloc, int, void>(
      (id, _) =>
          ClassificationStatementBloc(getIt(), getIt(), classificationId: id),
    );
  }
}
