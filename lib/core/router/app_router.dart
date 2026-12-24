import 'package:aoun_dashboard_app/features/app_users/presentation/screens/app_user_form/presentation/screen/app_user_form_screen.dart';
import 'package:aoun_dashboard_app/features/app_users/presentation/screens/app_users_list/presentation/screen/app_users_list_screen.dart';
import 'package:aoun_dashboard_app/features/auth/presentation/screens/login/presentation/screen/login_screen.dart';
import 'package:aoun_dashboard_app/features/clients/models/client_details_model.dart';
import 'package:aoun_dashboard_app/features/clients/presentation/screens/blacklist/presentation/screen/blacklist_screen.dart';
import 'package:aoun_dashboard_app/features/clients/presentation/screens/client_details/presentation/screen/client_details_screen.dart';
import 'package:aoun_dashboard_app/features/clients/presentation/screens/client_form/presentation/screen/client_form_screen.dart';
import 'package:aoun_dashboard_app/features/clients/presentation/screens/clients_list/presentation/screen/clients_list_screen.dart';
import 'package:aoun_dashboard_app/features/contracts/models/contract_client_ref.dart';
import 'package:aoun_dashboard_app/features/contracts/models/contract_details_model.dart';
import 'package:aoun_dashboard_app/features/contracts/presentation/screens/client_orders/presentation/screen/client_orders_screen.dart';
import 'package:aoun_dashboard_app/features/contracts/presentation/screens/contract_collect/presentation/screen/contract_collect_screen.dart';
import 'package:aoun_dashboard_app/features/contracts/presentation/screens/contract_details/presentation/screen/contract_details_screen.dart';
import 'package:aoun_dashboard_app/features/contracts/presentation/screens/contract_form/presentation/screen/contract_form_screen.dart';
import 'package:aoun_dashboard_app/features/contracts/presentation/screens/contracts_list/presentation/screen/contracts_list_screen.dart';
import 'package:aoun_dashboard_app/features/contracts/presentation/screens/direct_contract/presentation/screen/direct_contract_screen.dart';
import 'package:aoun_dashboard_app/features/contracts/presentation/screens/direct_supplier_invoice/data/direct_invoice_args.dart';
import 'package:aoun_dashboard_app/features/contracts/presentation/screens/direct_supplier_invoice/presentation/screen/direct_supplier_invoice_screen.dart';
import 'package:aoun_dashboard_app/features/contracts/presentation/shared/contract_edit_gate.dart';
import 'package:aoun_dashboard_app/features/home/presentation/screens/balance_check/presentation/screen/balance_check_screen.dart';
import 'package:aoun_dashboard_app/features/home/presentation/screens/due_installments/presentation/screen/due_installments_screen.dart';
import 'package:aoun_dashboard_app/features/home/presentation/screens/home/presentation/screen/home_screen.dart';
import 'package:aoun_dashboard_app/features/representatives/models/representative_model.dart';
import 'package:aoun_dashboard_app/features/representatives/presentation/screens/commission_payouts/presentation/screen/commission_payouts_screen.dart';
import 'package:aoun_dashboard_app/features/representatives/presentation/screens/representative_details/presentation/screen/representative_details_screen.dart';
import 'package:aoun_dashboard_app/features/representatives/presentation/screens/representative_form/presentation/screen/representative_form_screen.dart';
import 'package:aoun_dashboard_app/features/representatives/presentation/screens/representative_requests/presentation/screen/representative_requests_screen.dart';
import 'package:aoun_dashboard_app/features/representatives/presentation/screens/representative_statement/presentation/screen/representative_statement_screen.dart';
import 'package:aoun_dashboard_app/features/representatives/presentation/screens/representative_treasuries/presentation/screen/representative_treasuries_screen.dart';
import 'package:aoun_dashboard_app/features/representatives/presentation/screens/representatives_list/presentation/screen/representatives_list_screen.dart';
import 'package:aoun_dashboard_app/features/treasury/presentation/screens/treasuries_list/presentation/screen/treasuries_list_screen.dart';
import 'package:aoun_dashboard_app/features/treasury/presentation/screens/treasury_details/presentation/screen/treasury_details_screen.dart';
import 'package:aoun_dashboard_app/features/treasury/presentation/screens/treasury_form/presentation/screen/treasury_form_screen.dart';
import 'package:aoun_dashboard_app/features/treasury/presentation/screens/treasury_operations/presentation/screen/treasury_operations_screen.dart';
import 'package:aoun_dashboard_app/features/treasury/presentation/screens/treasury_transfers/presentation/screen/treasury_transfers_screen.dart';
import 'package:aoun_dashboard_app/features/treasury/presentation/screens/vouchers_list/presentation/screen/vouchers_list_screen.dart';
import 'package:aoun_dashboard_app/features/treasury/presentation/screens/voucher_details/presentation/screen/voucher_details_screen.dart';
import 'package:aoun_dashboard_app/features/treasury/presentation/screens/voucher_form/presentation/screen/voucher_form_screen.dart';
import 'package:aoun_dashboard_app/features/treasury/presentation/screens/finance/presentation/screen/finance_screen.dart';
import 'package:aoun_dashboard_app/features/treasury/presentation/screens/monthly_profits/presentation/screen/monthly_profits_screen.dart';
import 'package:aoun_dashboard_app/features/treasury/presentation/screens/financial_separation/presentation/screen/financial_separation_screen.dart';
import 'package:aoun_dashboard_app/features/treasury/models/treasury_model.dart';
import 'package:aoun_dashboard_app/features/treasury/models/voucher_model.dart';
import 'package:aoun_dashboard_app/features/treasury/models/finance_entry_model.dart';
import 'package:aoun_dashboard_app/features/splash/splash_screen.dart';
import 'package:aoun_dashboard_app/features/contracts/models/lookup_models.dart';
import 'package:aoun_dashboard_app/features/suppliers/models/purchase_invoice_model.dart';
import 'package:aoun_dashboard_app/features/sub_accounts/models/sub_account_model.dart';
import 'package:aoun_dashboard_app/features/sub_accounts/models/sub_account_transfer_model.dart';
import 'package:aoun_dashboard_app/features/sub_accounts/presentation/screens/sub_account_statement/presentation/screen/sub_account_statement_screen.dart';
import 'package:aoun_dashboard_app/features/sub_accounts/presentation/screens/sub_account_transfers/presentation/screen/sub_account_transfers_screen.dart';
import 'package:aoun_dashboard_app/features/sub_accounts/presentation/screens/sub_account_vouchers/presentation/screen/sub_account_vouchers_screen.dart';
import 'package:aoun_dashboard_app/features/sub_accounts/presentation/screens/sub_accounts_list/presentation/screen/sub_accounts_list_screen.dart';
import 'package:aoun_dashboard_app/features/suppliers/presentation/screens/purchase_invoice_details/presentation/screen/purchase_invoice_details_screen.dart';
import 'package:aoun_dashboard_app/features/suppliers/presentation/screens/purchase_invoice_form/presentation/screen/purchase_invoice_form_screen.dart';
import 'package:aoun_dashboard_app/features/suppliers/presentation/screens/purchase_invoices_list/presentation/screen/purchase_invoices_list_screen.dart';
import 'package:aoun_dashboard_app/features/suppliers/presentation/screens/supplier_statement/presentation/screen/supplier_statement_screen.dart';
import 'package:aoun_dashboard_app/features/suppliers/presentation/screens/suppliers_list/presentation/screen/suppliers_list_screen.dart';
import 'package:aoun_dashboard_app/features/inventory/models/product_model.dart';
import 'package:aoun_dashboard_app/features/inventory/models/warehouse_model.dart';
import 'package:aoun_dashboard_app/features/inventory/presentation/screens/categories/presentation/screen/categories_screen.dart';
import 'package:aoun_dashboard_app/features/inventory/presentation/screens/inventory/presentation/screen/inventory_screen.dart';
import 'package:aoun_dashboard_app/features/inventory/presentation/screens/product_details/presentation/screen/product_details_screen.dart';
import 'package:aoun_dashboard_app/features/inventory/presentation/screens/product_form/presentation/screen/product_form_screen.dart';
import 'package:aoun_dashboard_app/features/inventory/presentation/screens/products/presentation/screen/products_screen.dart';
import 'package:aoun_dashboard_app/features/inventory/presentation/screens/stock_alerts/presentation/screen/stock_alerts_screen.dart';
import 'package:aoun_dashboard_app/features/inventory/presentation/screens/warehouse_details/presentation/screen/warehouse_details_screen.dart';
import 'package:aoun_dashboard_app/features/inventory/presentation/screens/warehouses/presentation/screen/warehouses_screen.dart';
import 'package:aoun_dashboard_app/features/shareholders/models/profit_settlement_model.dart';
import 'package:aoun_dashboard_app/features/shareholders/models/shareholder_model.dart';
import 'package:aoun_dashboard_app/features/shareholders/presentation/screens/classification_statement/presentation/screen/classification_statement_screen.dart';
import 'package:aoun_dashboard_app/features/shareholders/presentation/screens/classifications/presentation/screen/classifications_screen.dart';
import 'package:aoun_dashboard_app/features/shareholders/presentation/screens/company_statement/presentation/screen/company_statement_screen.dart';
import 'package:aoun_dashboard_app/features/shareholders/presentation/screens/profit_distribution/presentation/screen/profit_distribution_screen.dart';
import 'package:aoun_dashboard_app/features/shareholders/presentation/screens/settlement_details/presentation/screen/capitalization_result_screen.dart';
import 'package:aoun_dashboard_app/features/shareholders/presentation/screens/settlement_details/presentation/screen/settlement_details_screen.dart';
import 'package:aoun_dashboard_app/features/shareholders/presentation/screens/settlements/presentation/screen/settlements_screen.dart';
import 'package:aoun_dashboard_app/features/shareholders/presentation/screens/shareholder_details/presentation/screen/shareholder_details_screen.dart';
import 'package:aoun_dashboard_app/features/shareholders/presentation/screens/shareholder_form/presentation/screen/shareholder_form_screen.dart';
import 'package:aoun_dashboard_app/features/shareholders/presentation/screens/shareholders_list/presentation/screen/shareholders_list_screen.dart';
import 'package:aoun_dashboard_app/main.dart';
import 'package:go_router/go_router.dart';

abstract class AppRouter {
  // ─── Routes ──────────────────────────────────────────────────
  static const String splash = '/';
  static const String initialRoot = home;
  static const String login = '/login';

  static const String home = '/home';

  /// كل الأقساط المستحقة هذا الأسبوع (من زرار "عرض الكل" في الرئيسية).
  static const String dueInstallments = '/home/due-installments';

  /// فحص التوازن المالي — للأدمن بس.
  static const String balanceCheck = '/home/balance-check';
  static const String orders = '/orders';
  static const String orderDetail = '/orders/:id';
  static const String deliverySuccess = '/orders/delivery-success';

  static const String invoices = '/invoices';
  static const String newInvoice = '/invoices/new';
  static const String invoiceSuccess = '/invoices/success';
  static const String invoiceDetail = '/invoices/:id';

  static const String chat = '/chat';
  static const String statement = '/statement';
  static const String notifications = '/notifications';
  static const String profile = '/profile';
  static const String settings = '/settings';

  // ─── Clients ─────────────────────────────────────────────────
  static const String clients = '/clients';
  static const String clientsBlacklist = '/clients/blacklist';
  static const String clientCreate = '/clients/new';
  static const String clientDetails = '/clients/:id';
  static const String clientEdit = '/clients/:id/edit';

  static String clientDetailsPath(int id) => '/clients/$id';

  /// ابعت `ClientDetails` في `extra` — الفورم محتاج كل القيم الحالية.
  static String clientEditPath(int id) => '/clients/$id/edit';

  // ─── Contracts (المبيعات) ─────────────────────────────────────
  static const String contracts = '/contracts';
  static const String contractCreate = '/contracts/new';
  static const String contractDetails = '/contracts/:id';
  static const String contractEdit = '/contracts/:id/edit';

  /// فاتورة المورد بتاعة العقد المباشر — ابعت `DirectInvoiceArgs` في
  /// `extra`، وبترجع `SupplierInvoiceDraft` بـ `pop` (مبتحفظش حاجة).
  static const String directContractInvoice = '/contracts/direct/invoice';
  static const String contractCollect = '/contracts/:id/collect';
  static const String contractPaymentEdit =
      '/contracts/:id/payments/:voucherId/edit';
  static const String clientOrders = '/client-orders';

  static String contractDetailsPath(int id) => '/contracts/$id';

  /// [clientId] بيتحدد مسبقاً في الفورم (ابعت `ContractClientRef` في
  /// `extra` عشان الاسم يظهر على طول)، و[direct] = عقد مباشر.
  static String contractCreatePath({int? clientId, bool direct = false}) =>
      _withQuery(contractCreate, {
        if (clientId != null) 'clientId': '$clientId',
        if (direct) 'direct': '1',
      });

  /// ابعت `ContractDetails` في `extra` — الفورم بيتملي منها، ومن غيرها
  /// بيحمّلها الأول.
  static String contractEditPath(int id) => '/contracts/$id/edit';

  /// شاشة التحصيل، و[amount] بيتعبّى مسبقاً (قيمة القسط القادم).
  static String contractCollectPath(int id, {num? amount}) => _withQuery(
    '/contracts/$id/collect',
    {if (amount != null) 'amount': '$amount'},
  );

  /// تعديل دفعة — [voucherId] = `payments[].id` في تفاصيل العقد.
  static String contractPaymentEditPath(int id, int voucherId) =>
      '/contracts/$id/payments/$voucherId/edit';

  // ─── Representatives (المناديب) ───────────────────────────────
  static const String representatives = '/representatives';
  static const String representativeCreate = '/representatives/new';
  static const String representativesTreasuries = '/representatives/treasuries';
  static const String commissionPayouts = '/representatives/payouts';
  static const String representativeRequests = '/representatives/requests';
  static const String representativeDetails = '/representatives/:id';
  static const String representativeEdit = '/representatives/:id/edit';
  static const String representativeStatement =
      '/representatives/:id/statement';

  /// "حسابي" — كشف حساب المندوب الحالي (`representatives/me/statement`).
  static const String myAccount = '/my-account';

  static String representativeDetailsPath(int id) => '/representatives/$id';

  /// ابعت `Representative` في `extra` عشان الفورم يتملي على طول.
  /// [deactivate]: الحالة بتبدأ "غير نشط" (بديل الحذف).
  static String representativeEditPath(int id, {bool deactivate = false}) =>
      _withQuery('/representatives/$id/edit', {
        if (deactivate) 'deactivate': '1',
      });

  /// `0` = الإدارة.
  static String representativeStatementPath(int id) =>
      '/representatives/$id/statement';

  // ─── Treasury (الخزن والسندات) ────────────────────────────────
  static const String treasuries = '/treasuries';
  static const String treasuryCreate = '/treasuries/new';

  /// حركات كل الخزن (فوقها Chips للفلترة بالخزنة).
  static const String treasuryOperations = '/treasuries/operations';
  static const String treasuryTransfers = '/treasuries/transfers';
  static const String monthlyProfits = '/treasuries/monthly-profits';
  static const String treasuryDetails = '/treasuries/:id';
  static const String treasuryEdit = '/treasuries/:id/edit';

  static const String vouchers = '/vouchers';
  static const String voucherCreate = '/vouchers/new';
  static const String voucherDetails = '/vouchers/:id';
  static const String voucherEdit = '/vouchers/:id/edit';

  /// المصروفات والإيرادات في شاشة واحدة بـ TabBar.
  static const String finance = '/finance';
  static const String financialSeparation = '/financial-separation';

  /// ابعت `Treasury` في `extra` عشان الـ header يظهر على طول.
  static String treasuryDetailsPath(int id) => '/treasuries/$id';

  /// ابعت `Treasury` في `extra` عشان الفورم يتملي على طول.
  static String treasuryEditPath(int id) => '/treasuries/$id/edit';

  /// ابعت `Voucher` في `extra` عشان الإيصال يظهر على طول.
  static String voucherDetailsPath(int id) => '/vouchers/$id';

  /// ابعت `Voucher` في `extra` عشان الفورم يتملي على طول.
  static String voucherEditPath(int id) => '/vouchers/$id/edit';

  /// [revenues] = تبويب الإيرادات يبقى المفتوح.
  static String financePath({bool revenues = false}) =>
      _withQuery(finance, {if (revenues) 'tab': 'revenues'});

  // ─── Suppliers (الموردين وفواتير الشراء) ──────────────────────
  static const String suppliers = '/suppliers';
  static const String supplierStatement = '/suppliers/:id';

  static const String purchaseInvoices = '/purchase-invoices';
  static const String purchaseInvoiceCreate = '/purchase-invoices/new';
  static const String purchaseInvoiceDetails = '/purchase-invoices/:id';
  static const String purchaseInvoiceEdit = '/purchase-invoices/:id/edit';

  /// كشف حساب المورد.
  static String supplierStatementPath(int id) => '/suppliers/$id';

  /// [direct] = فاتورة مباشرة. [supplierId] بيتحدد مسبقاً في الفورم (ابعت
  /// `LookupItem` في `extra` عشان الاسم يظهر على طول).
  ///
  /// [productId] بيتحدد في أول صنف (من "طلب شراء" في تنبيهات المخزون) —
  /// للفاتورة المخزنية بس.
  static String purchaseInvoiceCreatePath({
    bool direct = false,
    int? supplierId,
    int? productId,
  }) => _withQuery(purchaseInvoiceCreate, {
    if (direct) 'direct': '1',
    if (supplierId != null) 'supplierId': '$supplierId',
    if (productId != null) 'productId': '$productId',
  });

  /// ابعت `PurchaseInvoiceDetails` في `extra` عشان التفاصيل تظهر على طول.
  static String purchaseInvoiceDetailsPath(int id) => '/purchase-invoices/$id';

  /// ابعت `PurchaseInvoiceDetails` في `extra` — الفورم بيتملي منها، ومن
  /// غيرها بيحمّلها الأول.
  static String purchaseInvoiceEditPath(int id) =>
      '/purchase-invoices/$id/edit';

  // ─── Sub-accounts (الحسابات الفرعية) ─────────────────────────
  static const String subAccounts = '/sub-accounts';
  static const String subAccountVouchers = '/sub-accounts/vouchers';

  /// ابعت `SubAccountTransfersFilter` في `extra` عشان الليستة تتفتح
  /// متفلترة (من كشف حساب مثلاً).
  static const String subAccountTransfers = '/sub-accounts/transfers';
  static const String subAccountStatement = '/sub-accounts/:id';

  /// كشف الحساب. ابعت `SubAccount` في `extra` عشان الـ Header يظهر على طول.
  static String subAccountStatementPath(int id) => '/sub-accounts/$id';

  // ─── Inventory (المخازن والمنتجات) ───────────────────────────
  /// ملخص المخازن — الشاشة الرئيسية للموديول.
  static const String warehouses = '/warehouses';
  static const String warehouseDetails = '/warehouses/:id';

  /// جرد المخزون (كل المخازن)، و`?warehouseId=` لمخزن واحد.
  static const String inventory = '/inventory';
  static const String stockAlerts = '/inventory/alerts';

  /// `?categoryId=` بيفتح الليستة على تصنيف معيّن.
  static const String products = '/products';
  static const String productCreate = '/products/new';
  static const String productDetails = '/products/:id';
  static const String productEdit = '/products/:id/edit';
  static const String categories = '/categories';

  /// ابعت `WarehouseSummary` (أو `Warehouse`) في `extra` عشان البيانات
  /// تظهر على طول من غير طلب.
  static String warehouseDetailsPath(int id) => '/warehouses/$id';

  static String inventoryPath({int? warehouseId}) => _withQuery(inventory, {
    if (warehouseId != null) 'warehouseId': '$warehouseId',
  });

  static String productsPath({int? categoryId}) => _withQuery(products, {
    if (categoryId != null) 'categoryId': '$categoryId',
  });

  /// ابعت `Product` في `extra` عشان التفاصيل تظهر على طول.
  static String productDetailsPath(int id) => '/products/$id';

  /// ابعت `Product` في `extra` — الفورم بيتملي منه، ومن غيره بيحمّله الأول.
  static String productEditPath(int id) => '/products/$id/edit';

  // ─── Shareholders (المساهمين والأرباح) ───────────────────────
  // Admin و GeneralManager بس (`Shareholders.View`).
  static const String shareholders = '/shareholders';
  static const String shareholderCreate = '/shareholders/new';

  /// معاينة توزيع الأرباح، والتسوية، ورسملة الكل.
  static const String profitDistribution = '/shareholders/profit-distribution';

  /// سجل التسويات.
  static const String profitSettlements = '/shareholders/settlements';
  static const String profitSettlementDetails = '/shareholders/settlements/:id';

  /// نتيجة "إضافة الكل لرأس المال" — ابعت `ProfitSettlement` في `extra`.
  static const String capitalizationResult =
      '/shareholders/capitalization-result';

  /// كشف أرباح الشركة.
  static const String companyProfitStatement = '/shareholders/company';

  /// تصنيفات رأس المال.
  static const String capitalClassifications = '/shareholders/classifications';
  static const String capitalClassificationStatement =
      '/shareholders/classifications/:id';

  static const String shareholderDetails = '/shareholders/:id';
  static const String shareholderEdit = '/shareholders/:id/edit';

  /// ابعت `Shareholder` في `extra` عشان البيانات تظهر على طول.
  /// ⚠️ الشركة (`id = 0`) ملهاش تفاصيل — افتح [companyProfitStatement].
  static String shareholderDetailsPath(int id) => '/shareholders/$id';

  /// ابعت `Shareholder` في `extra` — الفورم بيتملي منه، ومن غيره بيحمّله.
  static String shareholderEditPath(int id) => '/shareholders/$id/edit';

  /// [justRan] = جاية من تنفيذ التسوية (بيظهر شريط النجاح). ابعت
  /// `ProfitSettlement` في `extra` عشان متتحمّلش تاني.
  static String profitSettlementPath(int id, {bool justRan = false}) =>
      _withQuery('/shareholders/settlements/$id', {if (justRan) 'done': '1'});

  /// ابعت `CapitalClassification` في `extra` عشان الاسم يظهر على طول.
  static String capitalClassificationStatementPath(int id) =>
      '/shareholders/classifications/$id';

  // ─── App users (المستخدمين) ──────────────────────────────────
  static const String appUsers = '/app-users';
  static const String appUserCreate = '/app-users/new';
  static const String appUserEdit = '/app-users/:id/edit';

  /// [id] GUID.
  static String appUserEditPath(String id) => '/app-users/$id/edit';

  /// `Uri` بيحط `?` في الآخر لو الـ query map فاضية، فبنبعت `null` بدلها.
  static String _withQuery(String path, Map<String, String> query) =>
      Uri(path: path, queryParameters: query.isEmpty ? null : query).toString();

  /// بيقرا `:id` كرقم، و`null` لو مش رقم صحيح.
  static int? _idParam(GoRouterState state) =>
      int.tryParse(state.pathParameters['id'] ?? '');

  // ─── Router
  static final GoRouter router = GoRouter(
    navigatorKey: navigatorKey,
    initialLocation: splash,
    routes: [
      GoRoute(path: splash, builder: (context, state) => const SplashScreen()),
      GoRoute(path: login, builder: (context, state) => const LoginScreen()),

      // ─── Home ──────────────────────────────────────────────
      GoRoute(path: home, builder: (context, state) => const HomeScreen()),
      GoRoute(
        path: dueInstallments,
        builder: (context, state) => const DueInstallmentsScreen(),
      ),
      GoRoute(
        path: balanceCheck,
        builder: (context, state) => const BalanceCheckScreen(),
      ),

      // ─── Clients ───────────────────────────────────────────
      // المسارات الثابتة قبل `:id` — go_router بياخد أول مسار مطابق.
      GoRoute(
        path: clients,
        builder: (context, state) => const ClientsListScreen(),
      ),
      GoRoute(
        path: clientsBlacklist,
        builder: (context, state) => const BlacklistScreen(),
      ),
      GoRoute(
        path: clientCreate,
        builder: (context, state) => const ClientFormScreen(),
      ),
      GoRoute(
        path: clientDetails,
        redirect: (context, state) => _idParam(state) == null ? clients : null,
        builder: (context, state) =>
            ClientDetailsScreen(clientId: _idParam(state)!),
      ),
      GoRoute(
        path: clientEdit,
        redirect: (context, state) => _idParam(state) == null ? clients : null,
        builder: (context, state) => ClientFormScreen(
          clientId: _idParam(state)!,
          initial: state.extra is ClientDetails
              ? state.extra as ClientDetails
              : null,
        ),
      ),

      // ─── Contracts ─────────────────────────────────────────
      // المسارات الثابتة قبل `:id`.
      GoRoute(
        path: contracts,
        builder: (context, state) => const ContractsListScreen(),
      ),
      GoRoute(
        path: contractCreate,
        builder: (context, state) {
          final extra = state.extra;
          final query = state.uri.queryParameters;
          final clientId = int.tryParse(query['clientId'] ?? '');
          final client = extra is ContractClientRef
              ? extra
              : (clientId == null ? null : ContractClientRef(id: clientId));
          if (query['direct'] == '1') {
            return DirectContractScreen(clientId: client?.id);
          }
          return ContractFormScreen(client: client);
        },
      ),
      GoRoute(
        path: directContractInvoice,
        redirect: (context, state) =>
            state.extra is DirectInvoiceArgs ? null : contracts,
        builder: (context, state) => DirectSupplierInvoiceScreen(
          args: state.extra! as DirectInvoiceArgs,
        ),
      ),
      GoRoute(
        path: contractDetails,
        redirect: (context, state) =>
            _idParam(state) == null ? contracts : null,
        builder: (context, state) =>
            ContractDetailsScreen(contractId: _idParam(state)!),
      ),
      GoRoute(
        path: contractEdit,
        redirect: (context, state) =>
            _idParam(state) == null ? contracts : null,
        builder: (context, state) => ContractEditGate(
          contractId: _idParam(state)!,
          initial: state.extra is ContractDetails
              ? state.extra as ContractDetails
              : null,
        ),
      ),
      GoRoute(
        path: contractCollect,
        redirect: (context, state) =>
            _idParam(state) == null ? contracts : null,
        builder: (context, state) => ContractCollectScreen(
          contractId: _idParam(state)!,
          amount: num.tryParse(state.uri.queryParameters['amount'] ?? ''),
        ),
      ),
      GoRoute(
        path: contractPaymentEdit,
        redirect: (context, state) =>
            _idParam(state) == null ||
                int.tryParse(state.pathParameters['voucherId'] ?? '') == null
            ? contracts
            : null,
        builder: (context, state) => ContractCollectScreen(
          contractId: _idParam(state)!,
          voucherId: int.parse(state.pathParameters['voucherId']!),
        ),
      ),
      GoRoute(
        path: clientOrders,
        builder: (context, state) => const ClientOrdersScreen(),
      ),

      // ─── Representatives ───────────────────────────────────
      // المسارات الثابتة قبل `:id`.
      GoRoute(
        path: representatives,
        builder: (context, state) => const RepresentativesListScreen(),
      ),
      GoRoute(
        path: representativeCreate,
        builder: (context, state) => const RepresentativeFormScreen(),
      ),
      GoRoute(
        path: representativesTreasuries,
        builder: (context, state) => const RepresentativeTreasuriesScreen(),
      ),
      GoRoute(
        path: commissionPayouts,
        builder: (context, state) => const CommissionPayoutsScreen(),
      ),
      GoRoute(
        path: representativeRequests,
        builder: (context, state) => const RepresentativeRequestsScreen(),
      ),
      GoRoute(
        path: representativeDetails,
        redirect: (context, state) =>
            _idParam(state) == null ? representatives : null,
        builder: (context, state) =>
            RepresentativeDetailsScreen(representativeId: _idParam(state)!),
      ),
      GoRoute(
        path: representativeEdit,
        redirect: (context, state) =>
            _idParam(state) == null ? representatives : null,
        builder: (context, state) => RepresentativeFormScreen(
          representativeId: _idParam(state)!,
          initial: state.extra is Representative
              ? state.extra as Representative
              : null,
          deactivate: state.uri.queryParameters['deactivate'] == '1',
        ),
      ),
      GoRoute(
        path: representativeStatement,
        redirect: (context, state) =>
            _idParam(state) == null ? representatives : null,
        builder: (context, state) =>
            RepresentativeStatementScreen(representativeId: _idParam(state)),
      ),
      GoRoute(
        path: myAccount,
        builder: (context, state) => const RepresentativeStatementScreen(),
      ),

      // ─── Treasury ──────────────────────────────────────────
      // المسارات الثابتة قبل `:id`.
      GoRoute(
        path: treasuries,
        builder: (context, state) => const TreasuriesListScreen(),
      ),
      GoRoute(
        path: treasuryCreate,
        builder: (context, state) => const TreasuryFormScreen(),
      ),
      GoRoute(
        path: treasuryOperations,
        builder: (context, state) => const TreasuryOperationsScreen(),
      ),
      GoRoute(
        path: treasuryTransfers,
        builder: (context, state) => const TreasuryTransfersScreen(),
      ),
      GoRoute(
        path: monthlyProfits,
        builder: (context, state) => const MonthlyProfitsScreen(),
      ),
      GoRoute(
        path: treasuryDetails,
        redirect: (context, state) =>
            _idParam(state) == null ? treasuries : null,
        builder: (context, state) => TreasuryDetailsScreen(
          treasuryId: _idParam(state)!,
          initial: state.extra is Treasury ? state.extra as Treasury : null,
        ),
      ),
      GoRoute(
        path: treasuryEdit,
        redirect: (context, state) =>
            _idParam(state) == null ? treasuries : null,
        builder: (context, state) => TreasuryFormScreen(
          treasuryId: _idParam(state)!,
          initial: state.extra is Treasury ? state.extra as Treasury : null,
        ),
      ),
      GoRoute(
        path: vouchers,
        builder: (context, state) => const VouchersListScreen(),
      ),
      GoRoute(
        path: voucherCreate,
        builder: (context, state) => const VoucherFormScreen(),
      ),
      GoRoute(
        path: voucherDetails,
        redirect: (context, state) => _idParam(state) == null ? vouchers : null,
        builder: (context, state) => VoucherDetailsScreen(
          voucherId: _idParam(state)!,
          initial: state.extra is Voucher ? state.extra as Voucher : null,
        ),
      ),
      GoRoute(
        path: voucherEdit,
        redirect: (context, state) => _idParam(state) == null ? vouchers : null,
        builder: (context, state) => VoucherFormScreen(
          voucherId: _idParam(state)!,
          initial: state.extra is Voucher ? state.extra as Voucher : null,
        ),
      ),
      GoRoute(
        path: finance,
        builder: (context, state) => FinanceScreen(
          initialKind: state.uri.queryParameters['tab'] == 'revenues'
              ? FinanceKind.revenue
              : FinanceKind.expense,
        ),
      ),
      GoRoute(
        path: financialSeparation,
        builder: (context, state) => const FinancialSeparationScreen(),
      ),

      // ─── Sub-accounts ──────────────────────────────────────
      // المسارات الثابتة قبل `:id`.
      GoRoute(
        path: subAccounts,
        builder: (context, state) => const SubAccountsListScreen(),
      ),
      GoRoute(
        path: subAccountVouchers,
        builder: (context, state) => const SubAccountVouchersScreen(),
      ),
      GoRoute(
        path: subAccountTransfers,
        builder: (context, state) => SubAccountTransfersScreen(
          initialFilter: state.extra is SubAccountTransfersFilter
              ? state.extra as SubAccountTransfersFilter
              : null,
        ),
      ),
      GoRoute(
        path: subAccountStatement,
        redirect: (context, state) =>
            _idParam(state) == null ? subAccounts : null,
        builder: (context, state) => SubAccountStatementScreen(
          subAccountId: _idParam(state)!,
          initial: state.extra is SubAccount ? state.extra as SubAccount : null,
        ),
      ),

      // ─── Suppliers & purchase invoices ─────────────────────
      // المسارات الثابتة قبل `:id`.
      GoRoute(
        path: suppliers,
        builder: (context, state) => const SuppliersListScreen(),
      ),
      GoRoute(
        path: supplierStatement,
        redirect: (context, state) =>
            _idParam(state) == null ? suppliers : null,
        builder: (context, state) =>
            SupplierStatementScreen(supplierId: _idParam(state)!),
      ),
      GoRoute(
        path: purchaseInvoices,
        builder: (context, state) => const PurchaseInvoicesListScreen(),
      ),
      GoRoute(
        path: purchaseInvoiceCreate,
        builder: (context, state) {
          final query = state.uri.queryParameters;
          final supplierId = int.tryParse(query['supplierId'] ?? '');
          final extra = state.extra is LookupItem
              ? state.extra as LookupItem
              : null;
          final productId = int.tryParse(query['productId'] ?? '');
          return PurchaseInvoiceFormScreen(
            isDirect: query['direct'] == '1',
            productId: productId,
            supplier:
                extra ??
                (supplierId == null
                    ? null
                    : LookupItem(id: supplierId, name: '')),
          );
        },
      ),
      GoRoute(
        path: purchaseInvoiceDetails,
        redirect: (context, state) =>
            _idParam(state) == null ? purchaseInvoices : null,
        builder: (context, state) => PurchaseInvoiceDetailsScreen(
          invoiceId: _idParam(state)!,
          initial: state.extra is PurchaseInvoiceDetails
              ? state.extra as PurchaseInvoiceDetails
              : null,
        ),
      ),
      GoRoute(
        path: purchaseInvoiceEdit,
        redirect: (context, state) =>
            _idParam(state) == null ? purchaseInvoices : null,
        builder: (context, state) => PurchaseInvoiceFormScreen(
          invoiceId: _idParam(state)!,
          initial: state.extra is PurchaseInvoiceDetails
              ? state.extra as PurchaseInvoiceDetails
              : null,
        ),
      ),

      // ─── Inventory (المخازن والمنتجات) ─────────────────────
      // المسارات الثابتة قبل `:id`.
      GoRoute(
        path: warehouses,
        builder: (context, state) => const WarehousesScreen(),
      ),
      GoRoute(
        path: warehouseDetails,
        redirect: (context, state) =>
            _idParam(state) == null ? warehouses : null,
        builder: (context, state) {
          final extra = state.extra;
          return WarehouseDetailsScreen(
            warehouseId: _idParam(state)!,
            summary: extra is WarehouseSummary ? extra : null,
            warehouse: extra is Warehouse ? extra : null,
          );
        },
      ),
      GoRoute(
        path: inventory,
        builder: (context, state) => InventoryScreen(
          warehouseId: int.tryParse(
            state.uri.queryParameters['warehouseId'] ?? '',
          ),
        ),
      ),
      GoRoute(
        path: stockAlerts,
        builder: (context, state) => const StockAlertsScreen(),
      ),
      GoRoute(
        path: products,
        builder: (context, state) => ProductsScreen(
          categoryId: int.tryParse(
            state.uri.queryParameters['categoryId'] ?? '',
          ),
        ),
      ),
      GoRoute(
        path: productCreate,
        builder: (context, state) => const ProductFormScreen(),
      ),
      GoRoute(
        path: productDetails,
        redirect: (context, state) => _idParam(state) == null ? products : null,
        builder: (context, state) => ProductDetailsScreen(
          productId: _idParam(state)!,
          initial: state.extra is Product ? state.extra as Product : null,
        ),
      ),
      GoRoute(
        path: productEdit,
        redirect: (context, state) => _idParam(state) == null ? products : null,
        builder: (context, state) => ProductFormScreen(
          productId: _idParam(state)!,
          initial: state.extra is Product ? state.extra as Product : null,
        ),
      ),
      GoRoute(
        path: categories,
        builder: (context, state) => const CategoriesScreen(),
      ),

      // ─── App users ─────────────────────────────────────────
      GoRoute(
        path: appUsers,
        builder: (context, state) => const AppUsersListScreen(),
      ),
      GoRoute(
        path: appUserCreate,
        builder: (context, state) => const AppUserFormScreen(),
      ),
      GoRoute(
        path: appUserEdit,
        builder: (context, state) =>
            AppUserFormScreen(userId: state.pathParameters['id']),
      ),

      // ─── Shareholders (المسارات الثابتة قبل :id) ──────────────
      GoRoute(
        path: shareholders,
        builder: (context, state) => const ShareholdersListScreen(),
      ),
      GoRoute(
        path: shareholderCreate,
        builder: (context, state) => const ShareholderFormScreen(),
      ),
      GoRoute(
        path: profitDistribution,
        builder: (context, state) => const ProfitDistributionScreen(),
      ),
      GoRoute(
        path: profitSettlements,
        builder: (context, state) => const SettlementsScreen(),
      ),
      GoRoute(
        path: profitSettlementDetails,
        redirect: (context, state) =>
            _idParam(state) == null ? profitSettlements : null,
        builder: (context, state) => SettlementDetailsScreen(
          settlementId: _idParam(state)!,
          initial: state.extra is ProfitSettlement
              ? state.extra as ProfitSettlement
              : null,
          justRan: state.uri.queryParameters['done'] == '1',
        ),
      ),
      GoRoute(
        path: capitalizationResult,
        builder: (context, state) => CapitalizationResultScreen(
          result: state.extra is ProfitSettlement
              ? state.extra as ProfitSettlement
              : null,
        ),
      ),
      GoRoute(
        path: companyProfitStatement,
        builder: (context, state) => const CompanyStatementScreen(),
      ),
      GoRoute(
        path: capitalClassifications,
        builder: (context, state) => const ClassificationsScreen(),
      ),
      GoRoute(
        path: capitalClassificationStatement,
        redirect: (context, state) =>
            _idParam(state) == null ? capitalClassifications : null,
        builder: (context, state) =>
            ClassificationStatementScreen(classificationId: _idParam(state)!),
      ),
      GoRoute(
        path: shareholderDetails,
        // الشركة (id = 0) ملهاش تفاصيل — بتروح لكشفها.
        redirect: (context, state) => switch (_idParam(state)) {
          null => shareholders,
          Shareholder.companyId => companyProfitStatement,
          _ => null,
        },
        builder: (context, state) => ShareholderDetailsScreen(
          shareholderId: _idParam(state)!,
          initial: state.extra is Shareholder
              ? state.extra as Shareholder
              : null,
        ),
      ),
      GoRoute(
        path: shareholderEdit,
        redirect: (context, state) {
          final id = _idParam(state);
          return id == null || id == Shareholder.companyId
              ? shareholders
              : null;
        },
        builder: (context, state) => ShareholderFormScreen(
          shareholderId: _idParam(state)!,
          initial: state.extra is Shareholder
              ? state.extra as Shareholder
              : null,
        ),
      ),
    ],
  );
}
