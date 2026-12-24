import 'package:aoun_dashboard_app/features/suppliers/data/purchase_invoices_data_source.dart';
import 'package:aoun_dashboard_app/features/suppliers/data/suppliers_data_source.dart';
import 'package:aoun_dashboard_app/features/suppliers/models/purchase_invoice_model.dart';
import 'package:aoun_dashboard_app/features/suppliers/models/supplier_change.dart';
import 'package:aoun_dashboard_app/features/suppliers/presentation/screens/purchase_invoice_details/presentation/logic/purchase_invoice_details_bloc.dart';
import 'package:aoun_dashboard_app/features/suppliers/presentation/screens/purchase_invoice_form/presentation/logic/purchase_invoice_form_bloc.dart';
import 'package:aoun_dashboard_app/features/suppliers/presentation/screens/purchase_invoices_list/presentation/logic/purchase_invoices_list_bloc.dart';
import 'package:aoun_dashboard_app/features/suppliers/presentation/screens/purchase_invoices_list/presentation/logic/purchase_invoices_summary_bloc.dart';
import 'package:aoun_dashboard_app/features/suppliers/presentation/screens/supplier_statement/presentation/logic/supplier_statement_bloc.dart';
import 'package:aoun_dashboard_app/features/suppliers/presentation/screens/suppliers_list/presentation/logic/suppliers_list_bloc.dart';
import 'package:aoun_dashboard_app/features/suppliers/presentation/shared/logic/purchase_invoice_actions_bloc.dart';
import 'package:aoun_dashboard_app/features/suppliers/presentation/shared/logic/supplier_actions_bloc.dart';
import 'package:aoun_dashboard_app/features/suppliers/presentation/shared/logic/supplier_form_bloc.dart';
import 'package:aoun_dashboard_app/features/suppliers/presentation/shared/logic/supplier_payment_bloc.dart';
import 'package:get_it/get_it.dart';

/// موديول الموردين وفواتير الشراء.
///
/// DataSource → `registerLazySingleton`، Bloc → `registerFactory`. الـ
/// blocs اللي محتاجة رقم (المورد / الفاتورة) بـ `registerFactoryParam`.
///
/// ⚠️ لازم بعد `Treasury` (`TreasuryChangeNotifier`) و`Contracts`
/// (`ContractLookupsDataSource`).
class SuppliersServiceLocator {
  static Future<void> execute({required GetIt getIt}) async {
    // ─── Shared ───────────────────────────────────────────────
    getIt.registerLazySingleton<SupplierChangeNotifier>(
      () => SupplierChangeNotifier(),
    );

    // ─── Data sources ─────────────────────────────────────────
    getIt.registerLazySingleton<SuppliersDataSource>(
      () => SuppliersDataSourceImpl(getIt()),
    );
    getIt.registerLazySingleton<PurchaseInvoicesDataSource>(
      () => PurchaseInvoicesDataSourceImpl(getIt()),
    );

    // ─── Blocs ────────────────────────────────────────────────
    getIt.registerFactory<SuppliersListBloc>(
      () => SuppliersListBloc(getIt(), getIt()),
    );
    getIt.registerFactoryParam<SupplierStatementBloc, int, void>(
      (supplierId, _) =>
          SupplierStatementBloc(getIt(), getIt(), supplierId: supplierId),
    );
    getIt.registerFactory<SupplierFormBloc>(
      () => SupplierFormBloc(getIt(), getIt(), getIt()),
    );
    getIt.registerFactory<SupplierActionsBloc>(
      () => SupplierActionsBloc(getIt(), getIt(), getIt(), getIt()),
    );
    getIt.registerFactory<SupplierPaymentBloc>(
      () => SupplierPaymentBloc(getIt(), getIt(), getIt()),
    );
    getIt.registerFactory<PurchaseInvoicesListBloc>(
      () => PurchaseInvoicesListBloc(getIt(), getIt()),
    );
    getIt.registerFactory<PurchaseInvoicesSummaryBloc>(
      () => PurchaseInvoicesSummaryBloc(getIt(), getIt()),
    );
    getIt.registerFactoryParam<
      PurchaseInvoiceDetailsBloc,
      int,
      PurchaseInvoiceDetails?
    >(
      (invoiceId, initial) => PurchaseInvoiceDetailsBloc(
        getIt(),
        getIt(),
        invoiceId: invoiceId,
        initial: initial,
      ),
    );
    getIt.registerFactory<PurchaseInvoiceActionsBloc>(
      () => PurchaseInvoiceActionsBloc(getIt(), getIt(), getIt()),
    );
    getIt.registerFactory<PurchaseInvoiceFormBloc>(
      () => PurchaseInvoiceFormBloc(getIt(), getIt(), getIt()),
    );
  }
}
