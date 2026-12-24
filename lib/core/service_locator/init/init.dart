import 'package:get_it/get_it.dart';

import '../app_users_service_locator/app_users_service_locator.dart';
import '../auth_service_locator/auth_service_locator.dart';
import '../clients_service_locator/clients_service_locator.dart';
import '../contracts_service_locator/contracts_service_locator.dart';
import '../home_service_locator/home_service_locator.dart';
import '../inventory_service_locator/inventory_service_locator.dart';
import '../representatives_service_locator/representatives_service_locator.dart';
import '../service_locator.dart';
import '../shareholders_service_locator/shareholders_service_locator.dart';
import '../sub_accounts_service_locator/sub_accounts_service_locator.dart';
import '../suppliers_service_locator/suppliers_service_locator.dart';
import '../theme_service_locator/theme_service_locator.dart';
import '../treasury_service_locator/treasury_service_locator.dart';

final GetIt getIt = GetIt.instance;

abstract interface class DI {
  static Future<void> execute() async {
    await SharedServiceLocator.execute(getIt: getIt);
    await AuthServiceLocator.execute(getIt: getIt);
    await ThemeServiceLocator.execute(getIt: getIt);
    await ClientsServiceLocator.execute(getIt: getIt);
    await ContractsServiceLocator.execute(getIt: getIt);
    await HomeServiceLocator.execute(getIt: getIt);
    await RepresentativesServiceLocator.execute(getIt: getIt);
    await AppUsersServiceLocator.execute(getIt: getIt);
    await TreasuryServiceLocator.execute(getIt: getIt);
    await SuppliersServiceLocator.execute(getIt: getIt);
    await SubAccountsServiceLocator.execute(getIt: getIt);
    await InventoryServiceLocator.execute(getIt: getIt);
    await ShareholdersServiceLocator.execute(getIt: getIt);
  }
}
