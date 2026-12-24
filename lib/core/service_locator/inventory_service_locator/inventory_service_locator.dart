import 'package:aoun_dashboard_app/features/inventory/data/products_data_source.dart';
import 'package:aoun_dashboard_app/features/inventory/data/warehouses_data_source.dart';
import 'package:aoun_dashboard_app/features/inventory/models/inventory_change.dart';
import 'package:aoun_dashboard_app/features/inventory/models/inventory_model.dart';
import 'package:aoun_dashboard_app/features/inventory/models/product_model.dart';
import 'package:aoun_dashboard_app/features/inventory/models/warehouse_model.dart';
import 'package:aoun_dashboard_app/features/inventory/presentation/screens/categories/presentation/logic/categories_list_bloc.dart';
import 'package:aoun_dashboard_app/features/inventory/presentation/screens/inventory/presentation/logic/inventory_bloc.dart';
import 'package:aoun_dashboard_app/features/inventory/presentation/screens/product_details/presentation/logic/product_details_bloc.dart';
import 'package:aoun_dashboard_app/features/inventory/presentation/screens/product_form/presentation/logic/product_form_bloc.dart';
import 'package:aoun_dashboard_app/features/inventory/presentation/screens/products/presentation/logic/products_list_bloc.dart';
import 'package:aoun_dashboard_app/features/inventory/presentation/screens/warehouse_details/presentation/logic/warehouse_details_bloc.dart';
import 'package:aoun_dashboard_app/features/inventory/presentation/screens/warehouses/presentation/logic/warehouses_summary_bloc.dart';
import 'package:aoun_dashboard_app/features/inventory/presentation/shared/logic/categories_bloc.dart';
import 'package:aoun_dashboard_app/features/inventory/presentation/shared/logic/category_actions_bloc.dart';
import 'package:aoun_dashboard_app/features/inventory/presentation/shared/logic/category_form_bloc.dart';
import 'package:aoun_dashboard_app/features/inventory/presentation/shared/logic/product_actions_bloc.dart';
import 'package:aoun_dashboard_app/features/inventory/presentation/shared/logic/stock_alerts_bloc.dart';
import 'package:aoun_dashboard_app/features/inventory/presentation/shared/logic/warehouse_actions_bloc.dart';
import 'package:aoun_dashboard_app/features/inventory/presentation/shared/logic/warehouse_form_bloc.dart';
import 'package:aoun_dashboard_app/features/inventory/presentation/shared/logic/warehouses_bloc.dart';
import 'package:get_it/get_it.dart';

/// موديول المخازن والمنتجات.
///
/// DataSource → `registerLazySingleton`، Bloc → `registerFactory`. الـ
/// blocs اللي محتاجة رقم أو فلتر بـ `registerFactoryParam`.
///
/// ⚠️ لازم بعد `Contracts` (`ContractLookupsDataSource` و
/// `ContractsChangeNotifier`) و`Suppliers` (`SupplierChangeNotifier`) —
/// [InventoryChangeNotifier] بيسمع لفواتير الشراء والعقود.
class InventoryServiceLocator {
  static Future<void> execute({required GetIt getIt}) async {
    // ─── Shared ───────────────────────────────────────────────
    getIt.registerLazySingleton<InventoryChangeNotifier>(
      () => InventoryChangeNotifier(
        supplierChanges: getIt(),
        contractChanges: getIt(),
      ),
    );

    // ─── Data sources ─────────────────────────────────────────
    getIt.registerLazySingleton<WarehousesDataSource>(
      () => WarehousesDataSourceImpl(getIt()),
    );
    getIt.registerLazySingleton<ProductsDataSource>(
      () => ProductsDataSourceImpl(getIt()),
    );

    // ─── Warehouses ───────────────────────────────────────────
    getIt.registerFactory<WarehousesSummaryBloc>(
      () => WarehousesSummaryBloc(getIt(), getIt()),
    );
    getIt.registerFactory<WarehousesBloc>(
      () => WarehousesBloc(getIt(), getIt()),
    );
    getIt.registerFactoryParam<WarehouseDetailsBloc, int, Warehouse?>(
      (warehouseId, initial) => WarehouseDetailsBloc(
        getIt(),
        getIt(),
        warehouseId: warehouseId,
        initial: initial,
      ),
    );
    getIt.registerFactory<WarehouseFormBloc>(
      () => WarehouseFormBloc(getIt(), getIt(), getIt()),
    );
    getIt.registerFactory<WarehouseActionsBloc>(
      () => WarehouseActionsBloc(getIt(), getIt(), getIt()),
    );
    getIt.registerFactoryParam<InventoryBloc, InventoryFilter?, void>(
      (filter, _) => InventoryBloc(
        getIt(),
        getIt(),
        initialFilter: filter ?? const InventoryFilter(),
      ),
    );
    getIt.registerFactory<StockAlertsBloc>(
      () => StockAlertsBloc(getIt(), getIt()),
    );

    // ─── Products & categories ────────────────────────────────
    getIt.registerFactoryParam<ProductsListBloc, int?, void>(
      (categoryId, _) =>
          ProductsListBloc(getIt(), getIt(), initialCategoryId: categoryId),
    );
    getIt.registerFactoryParam<ProductDetailsBloc, int, Product?>(
      (productId, initial) => ProductDetailsBloc(
        getIt(),
        getIt(),
        getIt(),
        productId: productId,
        initial: initial,
      ),
    );
    getIt.registerFactory<ProductFormBloc>(
      () => ProductFormBloc(getIt(), getIt(), getIt()),
    );
    getIt.registerFactory<ProductActionsBloc>(
      () => ProductActionsBloc(getIt(), getIt(), getIt()),
    );
    getIt.registerFactory<CategoriesBloc>(
      () => CategoriesBloc(getIt(), getIt()),
    );
    getIt.registerFactory<CategoriesListBloc>(
      () => CategoriesListBloc(getIt(), getIt()),
    );
    getIt.registerFactory<CategoryFormBloc>(
      () => CategoryFormBloc(getIt(), getIt()),
    );
    getIt.registerFactory<CategoryActionsBloc>(
      () => CategoryActionsBloc(getIt(), getIt()),
    );
  }
}
