import 'package:aoun_dashboard_app/features/sub_accounts/data/sub_accounts_data_source.dart';
import 'package:aoun_dashboard_app/features/sub_accounts/models/sub_account_change.dart';
import 'package:aoun_dashboard_app/features/sub_accounts/models/sub_account_model.dart';
import 'package:aoun_dashboard_app/features/sub_accounts/models/sub_account_transfer_model.dart';
import 'package:aoun_dashboard_app/features/sub_accounts/presentation/screens/sub_account_statement/presentation/logic/sub_account_statement_bloc.dart';
import 'package:aoun_dashboard_app/features/sub_accounts/presentation/screens/sub_account_transfers/presentation/logic/sub_account_transfers_bloc.dart';
import 'package:aoun_dashboard_app/features/sub_accounts/presentation/screens/sub_account_vouchers/presentation/logic/sub_account_vouchers_bloc.dart';
import 'package:aoun_dashboard_app/features/sub_accounts/presentation/screens/sub_accounts_list/presentation/logic/sub_accounts_list_bloc.dart';
import 'package:aoun_dashboard_app/features/sub_accounts/presentation/shared/logic/sub_account_actions_bloc.dart';
import 'package:aoun_dashboard_app/features/sub_accounts/presentation/shared/logic/sub_account_form_bloc.dart';
import 'package:aoun_dashboard_app/features/sub_accounts/presentation/shared/logic/sub_account_transfer_form_bloc.dart';
import 'package:aoun_dashboard_app/features/sub_accounts/presentation/shared/logic/sub_account_voucher_bloc.dart';
import 'package:get_it/get_it.dart';

/// موديول الحسابات الفرعية (الحسابات، والسندات، والتحويلات بينها).
///
/// DataSource → `registerLazySingleton`، Bloc → `registerFactory`. الـ
/// blocs اللي محتاجة رقم بـ `registerFactoryParam`.
///
/// ⚠️ لازم بعد `Treasury` (`TreasuryChangeNotifier`).
class SubAccountsServiceLocator {
  static Future<void> execute({required GetIt getIt}) async {
    // ─── Shared ───────────────────────────────────────────────
    getIt.registerLazySingleton<SubAccountChangeNotifier>(
      () => SubAccountChangeNotifier(),
    );

    // ─── Data sources ─────────────────────────────────────────
    getIt.registerLazySingleton<SubAccountsDataSource>(
      () => SubAccountsDataSourceImpl(getIt()),
    );

    // ─── Blocs ────────────────────────────────────────────────
    getIt.registerFactory<SubAccountsListBloc>(
      () => SubAccountsListBloc(getIt(), getIt()),
    );
    getIt.registerFactoryParam<SubAccountStatementBloc, int, SubAccount?>(
      (subAccountId, initial) => SubAccountStatementBloc(
        getIt(),
        getIt(),
        subAccountId: subAccountId,
        initial: initial,
      ),
    );
    getIt.registerFactory<SubAccountVouchersBloc>(
      () => SubAccountVouchersBloc(getIt(), getIt()),
    );
    getIt.registerFactoryParam<
      SubAccountTransfersBloc,
      SubAccountTransfersFilter?,
      void
    >(
      (initial, _) => SubAccountTransfersBloc(
        getIt(),
        getIt(),
        initial: initial ?? const SubAccountTransfersFilter(),
      ),
    );
    getIt.registerFactory<SubAccountFormBloc>(
      () => SubAccountFormBloc(getIt(), getIt()),
    );
    getIt.registerFactory<SubAccountVoucherBloc>(
      () => SubAccountVoucherBloc(getIt(), getIt(), getIt()),
    );
    getIt.registerFactory<SubAccountTransferFormBloc>(
      () => SubAccountTransferFormBloc(getIt(), getIt()),
    );
    getIt.registerFactory<SubAccountActionsBloc>(
      () => SubAccountActionsBloc(getIt(), getIt(), getIt()),
    );
  }
}
