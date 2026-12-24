import 'package:aoun_dashboard_app/features/contracts/data/contract_lookups_data_source.dart';
import 'package:aoun_dashboard_app/features/contracts/data/installments_data_source.dart';
import 'package:aoun_dashboard_app/features/contracts/models/contract_change.dart';
import 'package:aoun_dashboard_app/features/contracts/presentation/screens/client_orders/data/client_orders_data_source.dart';
import 'package:aoun_dashboard_app/features/contracts/presentation/screens/client_orders/presentation/logic/client_order_actions_bloc.dart';
import 'package:aoun_dashboard_app/features/contracts/presentation/screens/client_orders/presentation/logic/client_orders_bloc.dart';
import 'package:aoun_dashboard_app/features/contracts/presentation/screens/contract_collect/presentation/logic/contract_collect_bloc.dart';
import 'package:aoun_dashboard_app/features/contracts/presentation/screens/contract_details/data/contract_details_data_source.dart';
import 'package:aoun_dashboard_app/features/contracts/presentation/screens/contract_details/presentation/logic/contract_actions_bloc.dart';
import 'package:aoun_dashboard_app/features/contracts/presentation/screens/contract_details/presentation/logic/contract_details_bloc.dart';
import 'package:aoun_dashboard_app/features/contracts/presentation/screens/contract_form/data/contract_form_data_source.dart';
import 'package:aoun_dashboard_app/features/contracts/presentation/screens/contract_form/presentation/logic/client_picker_bloc.dart';
import 'package:aoun_dashboard_app/features/contracts/presentation/screens/contract_form/presentation/logic/contract_form_bloc.dart';
import 'package:aoun_dashboard_app/features/contracts/presentation/screens/contracts_list/data/contracts_list_data_source.dart';
import 'package:aoun_dashboard_app/features/contracts/presentation/screens/direct_contract/data/direct_contract_data_source.dart';
import 'package:aoun_dashboard_app/features/contracts/presentation/screens/direct_contract/presentation/logic/direct_contract_bloc.dart';
import 'package:aoun_dashboard_app/features/contracts/presentation/screens/direct_contract/presentation/logic/direct_contract_lookups_bloc.dart';
import 'package:aoun_dashboard_app/features/contracts/presentation/screens/direct_contract/presentation/logic/representative_rate_bloc.dart';
import 'package:aoun_dashboard_app/features/contracts/presentation/screens/contracts_list/presentation/logic/contracts_list_bloc.dart';
import 'package:aoun_dashboard_app/features/contracts/presentation/shared/logic/contract_lookups_bloc.dart';
import 'package:aoun_dashboard_app/core/session/session_manager.dart';
import 'package:get_it/get_it.dart';

/// موديول العقود (المبيعات) والتحصيل وطلبات العملاء.
///
/// DataSource → `registerLazySingleton`، Bloc → `registerFactory`
/// (كل شاشة تاخد instance جديد). محتاج `ClientsServiceLocator` قبله
/// (اختيار العميل بيستخدم `ClientsListDataSource`).
class ContractsServiceLocator {
  static Future<void> execute({required GetIt getIt}) async {
    // ─── Shared ───────────────────────────────────────────────
    // قناة التغييرات بين الشاشات — لازم instance واحد للموديول كله.
    getIt.registerLazySingleton<ContractsChangeNotifier>(
      () => ContractsChangeNotifier(),
    );

    // ─── Data sources ─────────────────────────────────────────
    // الـ lookups data source بيخزّن القوايم طول الجلسة، فلازم singleton.
    getIt.registerLazySingleton<ContractLookupsDataSource>(
      () => ContractLookupsDataSourceImpl(getIt()),
    );
    // الخزن والمناديب بتختلف من مستخدم للتاني (والدخول بحساب مندوب بيغيّر
    // المستخدم من غير logout)، فالكاش بيتمسح مع أي تغيير.
    getIt<SessionManager>().userChanges.listen(
      (_) => getIt<ContractLookupsDataSource>().clearCache(),
    );
    getIt.registerLazySingleton<ContractsListDataSource>(
      () => ContractsListDataSourceImpl(getIt()),
    );
    getIt.registerLazySingleton<ContractDetailsDataSource>(
      () => ContractDetailsDataSourceImpl(getIt()),
    );
    getIt.registerLazySingleton<ContractFormDataSource>(
      () => ContractFormDataSourceImpl(getIt()),
    );
    getIt.registerLazySingleton<ClientOrdersDataSource>(
      () => ClientOrdersDataSourceImpl(getIt()),
    );
    getIt.registerLazySingleton<InstallmentsDataSource>(
      () => InstallmentsDataSourceImpl(getIt()),
    );
    getIt.registerLazySingleton<DirectContractDataSource>(
      () => DirectContractDataSourceImpl(getIt()),
    );

    // ─── Blocs ────────────────────────────────────────────────
    getIt.registerFactory<ContractLookupsBloc>(
      () => ContractLookupsBloc(getIt()),
    );
    getIt.registerFactory<ContractsListBloc>(
      () => ContractsListBloc(getIt(), getIt()),
    );
    getIt.registerFactory<ContractDetailsBloc>(
      () => ContractDetailsBloc(getIt(), getIt()),
    );
    getIt.registerFactory<ContractActionsBloc>(
      () => ContractActionsBloc(getIt(), getIt(), getIt()),
    );
    getIt.registerFactory<ContractCollectBloc>(
      () => ContractCollectBloc(getIt(), getIt()),
    );
    getIt.registerFactory<ContractFormBloc>(
      () => ContractFormBloc(getIt(), getIt()),
    );
    getIt.registerFactory<ClientPickerBloc>(() => ClientPickerBloc(getIt()));
    // العقد المباشر — `SupplierChangeNotifier` و`TreasuryChangeNotifier`
    // بيتسجّلوا في موديولاتهم، والـ bloc بيتعمل وقت الاستخدام بس.
    getIt.registerFactory<DirectContractBloc>(
      () => DirectContractBloc(
        getIt(),
        getIt(),
        getIt(),
        getIt(),
        getIt(),
        getIt(),
      ),
    );
    getIt.registerFactory<DirectContractLookupsBloc>(
      () => DirectContractLookupsBloc(getIt(), getIt()),
    );
    getIt.registerFactory<RepresentativeRateBloc>(
      () => RepresentativeRateBloc(getIt()),
    );
    getIt.registerFactory<ClientOrdersBloc>(() => ClientOrdersBloc(getIt()));
    getIt.registerFactory<ClientOrderActionsBloc>(
      () => ClientOrderActionsBloc(getIt(), getIt()),
    );
  }
}
