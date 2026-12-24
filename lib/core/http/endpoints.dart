part of 'http.dart';

abstract interface class Endpoints {
  static const String baseUrl = 'https://taqseet.premiumasp.net';

  // ─── Auth ───────────────────────────────────────────────────
  static const String login = '/api/dashboard/auth/login';

  /// ⚠️ `/api/auth` مش `/api/dashboard` — نفس الكلام لـ [logout].
  static const String refreshToken = '/api/auth/refresh-token';
  static const String logout = '/api/auth/logout';

  /// `{ userId, userName, email, role, permissions[] }` — بيتنادى في الـ splash.
  static const String myPermissions = '/api/dashboard/auth/me/permissions';

  // ─── Dashboard · Home (الشاشة الرئيسية) ─────────────────────
  static const String homeSummary = '/api/dashboard/home-summary';
  static const String profitsLast6Months =
      '/api/dashboard/charts/profits-last-6-months';
  static const String topClientsThisMonth =
      '/api/dashboard/clients/top-this-month';

  /// Paginated: `pageIndex` و`pageSize` (أقصى قيمة 50).
  static const String installmentsDueThisWeek =
      '/api/dashboard/installments/due-this-week';

  /// تقيل على السيرفر — بيتحمّل في شاشته بس. بيرجع 403 للمندوب.
  static const String balanceCheck = '/api/dashboard/balance-check';

  // ─── Dashboard · Clients ────────────────────────────────────
  static const String clients = '/api/dashboard/clients';
  static const String clientsBlacklist = '/api/dashboard/clients/blacklist';

  static String clientDetails(int id) => '/api/dashboard/clients/$id';
  static String clientStatement(int clientId) =>
      '/api/dashboard/clients/$clientId/statement';
  static String clientContracts(int clientId) =>
      '/api/dashboard/clients/$clientId/contracts';
  static String clientPassword(int id) => '/api/dashboard/clients/$id/password';
  static String clientToggleActive(int id) =>
      '/api/dashboard/clients/$id/toggle-active';

  // ─── Dashboard · Contracts (المبيعات) ───────────────────────
  /// `GET` الليستة، و`POST` إنشاء عقد من المخزن.
  static const String contracts = '/api/dashboard/contracts';

  /// `POST` إنشاء عقد مباشر (من غير مخزن).
  static const String directContracts = '/api/dashboard/contracts/direct';

  /// `PUT` تعديل عقد من المخزن، و`DELETE` حذف عقد ملغي.
  static String contract(int id) => '/api/dashboard/contracts/$id';

  /// `PUT` تعديل عقد مباشر.
  static String directContract(int id) => '/api/dashboard/contracts/direct/$id';
  static String contractDetails(int id) =>
      '/api/dashboard/contracts/$id/details';

  /// `POST` إلغاء العقد (نفس `/return`).
  static String contractCancel(int id) => '/api/dashboard/contracts/$id/cancel';

  // ─── Installments (الأقساط والتحصيل) ─────────────────────────
  // ⚠️ المسار `/api/installments` مش `/api/dashboard`.

  /// `POST` تحصيل دفعة على العقد — السيرفر بيوزّعها على الأقساط بالترتيب.
  static const String installmentsPay = '/api/installments/pay';

  /// `PUT` تعديل دفعة، و`DELETE` حذفها. [voucherId] = `payments[].id`.
  static String installmentPayment(int voucherId) =>
      '/api/installments/payments/$voucherId';

  /// `POST` إلغاء كل الدفعات اللي لمست القسط ده.
  static String installmentCancelPayment(int installmentId) =>
      '/api/installments/$installmentId/cancel-payment';

  // ─── Dashboard · Lookups ────────────────────────────────────
  static const String productsLookup = '/api/dashboard/products/lookup';
  static const String warehousesLookup = '/api/dashboard/warehouses/lookup';
  static const String treasuriesLookup = '/api/dashboard/treasuries/lookup';
  static const String representativesLookup =
      '/api/dashboard/representatives/lookup';

  /// `[{ id, name }]` — ⚠️ `name` مش `fullName`. محتاجة `Suppliers.View`.
  static const String suppliersLookup = '/api/dashboard/suppliers/lookup';

  // ─── Dashboard · Client orders (طلبات تطبيق العملاء) ─────────
  static const String clientOrders = '/api/dashboard/client-orders';
  static String clientOrderReject(int id) =>
      '/api/dashboard/client-orders/$id/reject';
  static String clientOrderConvert(int id) =>
      '/api/dashboard/client-orders/$id/convert-to-contract';

  // ─── Dashboard · Representatives (المناديب) ─────────────────
  /// `GET` الليستة (paginated + `search`)، و`POST` إضافة مندوب.
  static const String representatives = '/api/dashboard/representatives';

  /// `GET` تفاصيل، و`PUT` تعديل، و`DELETE` حذف.
  static String representative(int id) => '/api/dashboard/representatives/$id';

  /// خزن المناديب وعمولاتهم — من غير pagination. المندوب بيرجعله نفسه بس.
  static const String representativesSubTreasuries =
      '/api/dashboard/representatives/sub-treasuries';

  /// كشف حساب مندوب للأدمن. [id] = 0 → "الإدارة" (العقود اللي ملهاش مندوب).
  static String representativeStatement(int id) =>
      '/api/dashboard/representatives/$id/statement';

  /// كشف حساب المندوب الحالي — للمندوب بس (أي دور تاني بياخد 403).
  static const String myRepresentativeStatement =
      '/api/dashboard/representatives/me/statement';

  /// `POST` صرف عمولة للمندوب.
  static String representativeCommissionPayout(int id) =>
      '/api/dashboard/representatives/$id/commission-payout';

  /// `GET` سجل صرف العمولات (paginated + `search`).
  static const String commissionPayouts =
      '/api/dashboard/representatives/commission-payouts';

  /// `PUT` تعديل سند عمولة، و`DELETE` حذفه. [id] = `voucherId`.
  static String commissionPayout(int id) =>
      '/api/dashboard/representatives/commission-payouts/$id';

  /// طلبات المناديب (للعرض بس).
  static const String representativeRequests =
      '/api/dashboard/representative-requests';

  // ─── Dashboard · App users (حسابات الدخول) ──────────────────
  // ⚠️ كلها من غير `{statusCode, message, data}` ما عدا [appUserRoles]
  // و[appUserImpersonate] — شوف `AppUsersDataSource`.

  /// `GET` كل المستخدمين (array من غير pagination)، و`POST` إضافة.
  static const String appUsers = '/api/dashboard/app-users';

  /// عليه الـ wrapper.
  static const String appUserRoles = '/api/dashboard/app-users/roles';

  /// `GET` تفاصيل، و`PUT` تعديل، و`DELETE` حذف. [id] = GUID.
  static String appUser(String id) => '/api/dashboard/app-users/$id';

  /// `POST` من غير body — عليه الـ wrapper. [id] = `appUser.id` (GUID).
  static String appUserImpersonate(String id) =>
      '/api/dashboard/app-users/$id/impersonate';

  // ─── Dashboard · Treasury (الخزن والسندات) ──────────────────
  // ⚠️ [treasuries] و[treasury] من غير `{statusCode, message, data}` —
  // شوف `TreasuriesDataSource`.

  /// `GET` كل الخزن (array من غير pagination)، و`POST` إضافة.
  static const String treasuries = '/api/dashboard/treasuries';

  /// `GET` تفاصيل، و`PUT` تعديل، و`DELETE` حذف.
  static String treasury(int id) => '/api/dashboard/treasuries/$id';

  /// حركات الخزن (paginated). من غير `treasuryId` = كل الخزن.
  static const String treasuryOperations =
      '/api/dashboard/treasuries/operations';

  /// `PUT` تعديل حركة، و`DELETE` حذفها (العملية الأصلية بتتعكس).
  static String treasuryOperation(int id) =>
      '/api/dashboard/treasuries/operations/$id';

  /// `GET` التحويلات (paginated)، و`POST` تحويل جديد.
  static const String treasuryTransfers = '/api/dashboard/treasuries/transfers';

  static String treasuryTransfer(int id) =>
      '/api/dashboard/treasuries/transfers/$id';

  /// `year` و`representativeId` (0 = الإدارة). المندوب بيتفرض عليه نفسه.
  static const String monthlyProfits =
      '/api/dashboard/treasuries/monthly-profits';

  /// 403 للمندوب.
  static const String financialSeparation =
      '/api/dashboard/financial-separation';

  /// `GET` السندات (paginated + `type` و`search` و`sortBy`)، و`POST` سند يدوي.
  static const String vouchers = '/api/dashboard/vouchers';

  static String voucher(int id) => '/api/dashboard/vouchers/$id';

  /// البحث عن طرف السند — 20 نتيجة بالكتير لكل نوع.
  static const String voucherParties = '/api/dashboard/vouchers/parties';

  /// تصنيفات رأس المال (paginated + `search`) — لسند المساهم، و`POST`
  /// إضافة تصنيف من موديول المساهمين.
  static const String capitalClassifications =
      '/api/dashboard/shareholders/capital-classifications';

  /// `GET` (paginated + `summary`)، و`POST` إضافة.
  static const String expenses = '/api/dashboard/expenses';
  static String expense(int id) => '/api/dashboard/expenses/$id';

  static const String revenues = '/api/dashboard/revenues';
  static String revenue(int id) => '/api/dashboard/revenues/$id';

  // ─── Dashboard · Sub-accounts (الحسابات الفرعية) ────────────
  /// `GET` الليستة (paginated + `search` / `representativeId` / `sort`)،
  /// و`POST` إضافة.
  static const String subAccounts = '/api/dashboard/sub-accounts';

  /// `GET` حساب، و`PUT` تعديل، و`DELETE` حذف.
  static String subAccount(int id) => '/api/dashboard/sub-accounts/$id';

  /// كشف الحساب — الـ pagination على السندات بس.
  static String subAccountStatement(int id) =>
      '/api/dashboard/sub-accounts/$id/statement';

  /// `POST` سند جديد على الحساب ([id] = id الحساب).
  static String subAccountVouchersOf(int id) =>
      '/api/dashboard/sub-accounts/$id/vouchers';

  /// `GET` كل السندات (`search` / `type` / `subAccountId`).
  static const String subAccountVouchers =
      '/api/dashboard/sub-accounts/vouchers';

  /// `PUT` / `DELETE` سند ([id] = id السند).
  static String subAccountVoucher(int id) =>
      '/api/dashboard/sub-accounts/vouchers/$id';

  /// `GET` الليستة (`fromSubAccountId` / `toSubAccountId` / `from` / `to`)،
  /// و`POST` إضافة.
  static const String subAccountTransfers =
      '/api/dashboard/sub-accounts/transfers';

  /// `PUT` / `DELETE` تحويل.
  static String subAccountTransfer(int id) =>
      '/api/dashboard/sub-accounts/transfers/$id';

  // ─── Dashboard · Suppliers (الموردين) ───────────────────────
  /// `GET` الليستة (`search` + `{summary, items: {صفحة}}`)، و`POST` إضافة.
  static const String suppliers = '/api/dashboard/suppliers';

  /// `GET` بيانات المورد، و`PUT` تعديل، و`DELETE` حذف.
  static String supplier(int id) => '/api/dashboard/suppliers/$id';

  /// كشف الحساب (`from` / `to` / `includeDrafts` / `representativeId`).
  static String supplierStatement(int id) =>
      '/api/dashboard/suppliers/$id/statement';

  /// `POST` دفعة مباشرة للمورد (بتتوزّع على الفواتير من الأقدم).
  static String supplierPayments(int id) =>
      '/api/dashboard/suppliers/$id/payments';

  /// `PUT` تعديل دفعة مباشرة، و`DELETE` حذفها. [voucherId] = `payments[].id`.
  static String supplierPayment(int id, int voucherId) =>
      '/api/dashboard/suppliers/$id/payments/$voucherId';

  // ─── Dashboard · Purchase invoices (فواتير الشراء) ───────────
  /// `GET` الليستة (paginated + `search` / `status` / `supplierId` /
  /// `representativeId`)، و`POST` فاتورة مخزنية.
  static const String purchaseInvoices =
      '/api/dashboard/supplier-purchase-invoices';

  /// 403 للمندوب — أرقام الشركة كلها.
  static const String purchaseInvoicesSummary =
      '/api/dashboard/supplier-purchase-invoices/summary';

  /// `POST` فاتورة مباشرة (من غير مخزن).
  static const String directPurchaseInvoices =
      '/api/dashboard/supplier-purchase-invoices/direct';

  /// `GET` تفاصيل، و`PUT` تعديل فاتورة مخزنية، و`DELETE` حذف.
  static String purchaseInvoice(int id) =>
      '/api/dashboard/supplier-purchase-invoices/$id';

  /// `PUT` تعديل فاتورة مباشرة.
  static String directPurchaseInvoice(int id) =>
      '/api/dashboard/supplier-purchase-invoices/$id/direct';

  /// `POST` تأكيد مسودة.
  static String purchaseInvoiceConfirm(int id) =>
      '/api/dashboard/supplier-purchase-invoices/$id/confirm';

  /// `POST` دفعة على الفاتورة دي بس (مبتتعدلش ولا بتتحذف).
  static String purchaseInvoicePayments(int id) =>
      '/api/dashboard/supplier-purchase-invoices/$id/payments';

  // ─── Dashboard · Warehouses & inventory (المخازن والمخزون) ────
  // المندوب: المخازن والجرد متفلترين على المخازن اللي فيها حركة من
  // عقوده أو فواتيره، بس الأرصدة والقيم أرقام المخزن كله.

  /// `GET` كل المخازن (array من غير pagination)، و`POST` إضافة.
  static const String warehouses = '/api/dashboard/warehouses';

  /// `GET` تفاصيل، و`PUT` تعديل (بيستبدل المخزن كله)، و`DELETE` حذف.
  static String warehouse(int id) => '/api/dashboard/warehouses/$id';

  /// ملخص المخازن بالأرقام (array من غير pagination).
  static const String warehousesSummary = '/api/dashboard/warehouses/summary';

  /// جرد المخزون (paginated): `warehouseId` / `search` / `onlyAvailable` /
  /// `onlyUnavailable`. كل صف = منتج في مخزن.
  static const String warehousesInventory =
      '/api/dashboard/warehouses/inventory';

  /// إجماليات الجرد بنفس فلاتر [warehousesInventory] (كل الصفوف مش الصفحة).
  static const String warehousesInventoryTotals =
      '/api/dashboard/warehouses/inventory/totals';

  /// تنبيهات المخزون (`level` اختياري) — من غير pagination.
  static const String inventoryAlerts = '/api/dashboard/inventory/alerts';

  // ─── Dashboard · Products & categories (المنتجات والتصنيفات) ──
  /// `GET` الليستة (paginated + `search` / `categoryId`)، و`POST` إضافة
  /// (multipart/form-data — الرد من غير wrapper).
  static const String products = '/api/dashboard/products';

  /// `GET` تفاصيل (من غير wrapper، و404 نص عادي)، و`PUT` تعديل (multipart،
  /// بيستبدل المنتج كله)، و`DELETE` حذف.
  static String product(int id) => '/api/dashboard/products/$id';

  /// `GET` الليستة (paginated + `search`)، و`POST` إضافة.
  static const String categories = '/api/dashboard/categories';

  /// `GET` تفاصيل، و`PUT` تعديل، و`DELETE` حذف (المنتجات بتفضل من غير تصنيف).
  static String category(int id) => '/api/dashboard/categories/$id';

  // ─── Dashboard · Shareholders (المساهمين والأرباح) ──────────
  // Admin و GeneralManager بس. Endpoints الصيانة (`sync-accrued-profit`،
  // `backfill-capital-vouchers`، `company-balance/consolidate-historical`،
  // `company-balance/reconcile-historical`) متتعملش في التطبيق.

  /// `GET` الليستة (paginated + `search`، وصف الشركة `id = 0` أول عنصر في
  /// الصفحة الأولى)، و`POST` إضافة مساهم.
  static const String shareholders = '/api/dashboard/shareholders';

  /// `GET` تفاصيل (404 لـ `id = 0`)، و`PUT` تعديل، و`DELETE` حذف.
  static String shareholder(int id) => '/api/dashboard/shareholders/$id';

  static const String shareholdersSummary =
      '/api/dashboard/shareholders/summary';

  /// الخزن النشطة من غير خزن الأرباح — لكل اختيار خزنة في الموديول.
  static const String shareholdersTreasuriesLookup =
      '/api/dashboard/shareholders/treasuries-lookup';

  /// `GET` حركات رأس المال (paginated + `classificationId`)، و`POST`
  /// إيداع/سحب.
  static String shareholderCapitalTransactions(int id) =>
      '/api/dashboard/shareholders/$id/capital-transactions';

  /// `PUT` تعديل إيداع/سحب، و`DELETE` حذفه (مش للرسملة).
  static String shareholderCapitalTransaction(int id, int transactionId) =>
      '/api/dashboard/shareholders/$id/capital-transactions/$transactionId';

  static String shareholderCapitalizeProfit(int id) =>
      '/api/dashboard/shareholders/$id/capitalize-profit';

  /// كشف حساب مساهم (`fromDate` / `toDate` / `transactionType` /
  /// `classificationId`).
  static String shareholderStatement(int id) =>
      '/api/dashboard/shareholders/$id/statement';

  static const String shareholdersCapitalizeAll =
      '/api/dashboard/shareholders/capitalize-all-profits';

  /// `POST` تنفيذ تسوية الأرباح.
  static const String profitSettlement =
      '/api/dashboard/shareholders/profit-settlement';

  /// `search` بيأثر على `lines` بس، مش على الإجماليات.
  static const String profitSettlementPreview =
      '/api/dashboard/shareholders/profit-settlement/preview';

  /// سجل التسويات (paginated + `search`).
  static const String profitSettlements =
      '/api/dashboard/shareholders/profit-settlements';

  static String profitSettlementDetails(int id) =>
      '/api/dashboard/shareholders/profit-settlements/$id';

  /// ⚠️ من غير `shareholders/`.
  static const String companyProfitStatement =
      '/api/dashboard/company-profit-statement';

  /// `POST` إيداع/سحب على رصيد الشركة.
  static const String companyBalanceTransactions =
      '/api/dashboard/shareholders/company-balance/transactions';

  /// `PUT` تعديل، و`DELETE` حذف — لازم معاهم `?source=`.
  static String companyBalanceTransaction(int transactionId) =>
      '/api/dashboard/shareholders/company-balance/transactions/$transactionId';

  /// `GET` تصنيف، و`PUT` تعديل، و`DELETE` حذف.
  static String capitalClassification(int id) =>
      '/api/dashboard/shareholders/capital-classifications/$id';

  /// كشف حساب تصنيف (`fromDate` / `toDate`).
  static String capitalClassificationStatement(int id) =>
      '/api/dashboard/shareholders/capital-classifications/$id/statement';
}
