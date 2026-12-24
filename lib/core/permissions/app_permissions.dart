part of 'permissions.dart';

/// أسماء الصلاحيات زي ما السيرفر بيرجعها بالظبط.
///
/// **ممنوع** صلاحية مكتوبة inline في أي شاشة — استخدم الثوابت دي.
abstract final class AppPermissions {
  const AppPermissions._();

  // ─── الرئيسية ─────────────────────────────────────────────
  static const String dashboardView = 'Dashboard.View';

  // ─── العملاء ──────────────────────────────────────────────
  static const String clientsView = 'Clients.View';
  static const String clientsFullAccess = 'Clients.FullAccess';

  // ─── الخزن ────────────────────────────────────────────────
  static const String treasuryView = 'Treasury.View';
  static const String treasuryFullAccess = 'Treasury.FullAccess';

  // ─── السندات والمصروفات والإيرادات ────────────────────────
  static const String vouchersFullAccess = 'Vouchers.FullAccess';

  // ─── الحسابات الفرعية والمساهمين والموردين ────────────────
  static const String subAccountsView = 'SubAccounts.View';
  static const String subAccountsFullAccess = 'SubAccounts.FullAccess';
  static const String shareholdersView = 'Shareholders.View';
  static const String shareholdersFullAccess = 'Shareholders.FullAccess';
  static const String suppliersView = 'Suppliers.View';
  static const String suppliersFullAccess = 'Suppliers.FullAccess';

  // ─── فواتير الشراء ────────────────────────────────────────
  static const String purchaseInvoicesView = 'PurchaseInvoices.View';
  static const String purchaseInvoicesFullAccess =
      'PurchaseInvoices.FullAccess';

  // ─── المخازن والمنتجات ────────────────────────────────────
  static const String warehousesView = 'Warehouses.View';
  static const String warehousesFullAccess = 'Warehouses.FullAccess';
  static const String productsView = 'Products.View';
  static const String productsFullAccess = 'Products.FullAccess';

  // ─── المناديب والمستخدمين ─────────────────────────────────
  /// إدارة المناديب وحسابات الدخول (Admin و GeneralManager بس).
  static const String userManagement = 'UserManagement';
}

/// أدوار المستخدم.
abstract final class AppRoles {
  const AppRoles._();

  static const String admin = 'Admin';
  static const String generalManager = 'GeneralManager';
  static const String supervisor = 'Supervisor';
  static const String accountant = 'Accountant';
  static const String representative = 'Representative';
}
