part of 'permissions.dart';

/// مصدر الحقيقة الوحيد لصلاحيات المستخدم الحالي ودوره.
///
/// الشاشات والـ widgets بتسأل الكلاس ده بدل ما تقرا الـ cache بنفسها.
/// بيتسجّل كـ `registerLazySingleton` في الـ service locator.
class PermissionsService {
  PermissionsService();

  Set<String> _permissions = const {};
  String? _role;

  /// الصلاحيات المحمّلة حالياً (نسخة للقراءة بس).
  Set<String> get permissions => Set.unmodifiable(_permissions);

  String? get role => _role;

  /// بتحمّل الصلاحيات والدور بعد تسجيل الدخول أو من الكاش عند الإقلاع.
  void load({Iterable<String>? permissions, String? role}) {
    _permissions = {...?permissions};
    _role = role;
  }

  /// بتفضّي كل حاجة عند تسجيل الخروج.
  void clear() {
    _permissions = const {};
    _role = null;
  }

  /// بتقرا الصلاحيات والدور من الـ JSON المخزّن للمستخدم.
  ///
  /// بتقبل `permissions` كـ ليستة strings، و`role` أو `userType` للدور.
  void loadFromUserJson(Map<String, dynamic>? user) {
    if (user == null) {
      clear();
      return;
    }

    final rawPermissions = user['permissions'];
    final parsed = rawPermissions is List
        ? rawPermissions.map((e) => e.toString()).where((e) => e.isNotEmpty)
        : const <String>[];

    load(
      permissions: parsed,
      role: (user['role'] ?? user['userType'])?.toString(),
    );
  }

  /// عنده الصلاحية دي؟
  bool has(String permission) => _permissions.contains(permission);

  /// عنده أي واحدة من الصلاحيات دي؟
  bool hasAny(Iterable<String> permissions) => permissions.any(has);

  /// عنده كل الصلاحيات دي؟
  bool hasAll(Iterable<String> permissions) => permissions.every(has);

  bool get isRepresentative => _role == AppRoles.representative;

  bool get isAdmin => _role == AppRoles.admin;

  // ─── اختصارات الشاشة الرئيسية ─────────────────────────────

  /// الشاشة الرئيسية كلها محتاجة `Dashboard.View`.
  bool get canViewDashboard => has(AppPermissions.dashboardView);

  /// فحص التوازن المالي: للأدمن بس، والسيرفر بيرجع 403 للمندوب.
  bool get canViewBalanceCheck => canViewDashboard && !isRepresentative;

  /// كروت "الأرباح الموزعة" و"ضريبة الربع": قيمتهم للمندوب دايماً 0،
  /// فبتتخفي عنه.
  bool get canViewCompanyFinancials => !isRepresentative;

  // ─── اختصارات موديول العملاء ──────────────────────────────

  /// يقدر يشوف ليستة العملاء وتفاصيلهم.
  ///
  /// `FullAccess` بتتضمن `View` ضمنياً.
  bool get canViewClients =>
      has(AppPermissions.clientsView) || canManageClients;

  /// يقدر يضيف ويعدّل ويحذف ويغيّر كلمة المرور ويفعّل/يعطّل.
  bool get canManageClients => has(AppPermissions.clientsFullAccess);

  /// القائمة السوداء مش بتتفلتر للمندوب على السيرفر، فبتتخفي عنه.
  bool get canViewBlacklist => canViewClients && !isRepresentative;

  /// `purchasePrice` (تكلفة العقد) بتتعرض للأدمن بس.
  bool get canViewPurchasePrice => !isRepresentative;

  /// فلاتر المندوب في شاشة عقود العميل بتتعرض للأدمن بس.
  bool get canFilterByRepresentative => !isRepresentative;

  // ─── اختصارات موديول العقود (المبيعات) ────────────────────
  // العقود بتستخدم صلاحيات العملاء نفسها: العرض `Clients.View`، والإنشاء
  // والتعديل والإلغاء والحذف والـ lookups `Clients.FullAccess`.

  /// يقدر يشوف ليستة المبيعات وتفاصيل العقد.
  bool get canViewContracts => canViewClients;

  /// يقدر ينشئ ويعدّل ويلغي ويحذف عقد، ويحمّل الـ lookups.
  bool get canManageContracts => canManageClients;

  /// يختار المندوب ونسبة عمولته في فورم العقد. للمندوب السيرفر بيحطه
  /// هو تلقائياً، فالحقول دي مش بتظهر له خالص.
  bool get canAssignRepresentative => !isRepresentative;

  /// عمولة المندوب ونسبتها بتتعرض للأدمن بس.
  bool get canViewCommission => !isRepresentative;

  /// طلبات العملاء: الـ endpoint مش بيتفلتر للمندوب (بيرجع كل الطلبات)،
  /// فبتتعرض للأدمن بس.
  bool get canViewClientOrders => canViewContracts && !isRepresentative;

  // ─── اختصارات موديول المناديب والمستخدمين ─────────────────

  bool get isAccountant => _role == AppRoles.accountant;

  /// قائمة المناديب وتفاصيلهم وإضافتهم وتعديلهم وحذفهم، وكشف حساب أي
  /// مندوب، وسجل صرف العمولات (Admin و GeneralManager).
  bool get canManageRepresentatives => has(AppPermissions.userManagement);

  /// خزن المناديب وعمولاتهم. المندوب بيرجعله نفسه بس.
  bool get canViewRepresentativeTreasuries =>
      has(AppPermissions.treasuryView) || canPayCommission;

  /// شاشة "حسابي" — `representatives/me/statement` للمندوب بس (أي دور
  /// تاني بياخد 403).
  bool get canViewMyStatement => isRepresentative;

  /// صرف عمولة وتعديل سندها وحذفه (Admin و GeneralManager و Accountant).
  bool get canPayCommission => has(AppPermissions.treasuryFullAccess);

  /// سجل صرف العمولات: المحاسب يقدر يعدّل ويحذف بس بياخد 403 على
  /// القائمة نفسها، فبتتخفي عنه.
  bool get canViewCommissionPayouts => canManageRepresentatives;

  /// طلبات المناديب (للعرض بس). المندوب بيرجعله طلباته هو.
  bool get canViewRepresentativeRequests => canViewClients;

  /// حسابات الدخول (`app-users/*`) والدخول بحساب مندوب.
  bool get canManageAppUsers => has(AppPermissions.userManagement);

  // ─── اختصارات موديول الخزن والسندات ───────────────────────

  bool get isSupervisor => _role == AppRoles.supervisor;

  /// الخزن والحركات والتحويلات والسندات والمصروفات والإيرادات والأرباح
  /// الشهرية (كل الأدوار).
  bool get canViewTreasury =>
      has(AppPermissions.treasuryView) || canManageTreasury;

  /// إضافة وتعديل وحذف الخزن والتحويلات (Admin و GeneralManager و
  /// Accountant).
  bool get canManageTreasury => has(AppPermissions.treasuryFullAccess);

  /// السندات والمصروفات والإيرادات (كل الأدوار ما عدا المشرف).
  bool get canManageVouchers => has(AppPermissions.vouchersFullAccess);

  // ─── اختصارات موديول الحسابات الفرعية ─────────────────────
  // Admin و GeneralManager و Representative. المندوب بيشوف حساباته هو بس
  // (السيرفر بيفلتر)، ومبيقدرش يختار أو يغيّر المالك.

  /// الليستة والكشف وكل السندات والتحويلات.
  bool get canViewSubAccounts =>
      has(AppPermissions.subAccountsView) || canManageSubAccounts;

  /// أي إضافة أو تعديل أو حذف (حساب، سند، تحويل).
  bool get canManageSubAccounts => has(AppPermissions.subAccountsFullAccess);

  /// اختيار المالك في الفورم وفلتر المالك في الليستة.
  bool get canAssignSubAccountOwner => !isRepresentative;

  bool get canManageShareholders => has(AppPermissions.shareholdersFullAccess);

  // ─── اختصارات موديول المساهمين والأرباح ───────────────────
  // الموديول كله للـ Admin و GeneralManager بس، ومخفي لباقي الأدوار.

  bool get isGeneralManager => _role == AppRoles.generalManager;

  /// قائمة المساهمين وتفاصيلهم، والتسويات، وكشف الشركة، والتصنيفات.
  bool get canViewShareholders =>
      (has(AppPermissions.shareholdersView) || canManageShareholders) &&
      (isAdmin || isGeneralManager);

  /// أي تعديل جوه الموديول (إضافة، إيداع/سحب، رسملة، تسوية، تصنيفات).
  bool get canEditShareholders => canViewShareholders && canManageShareholders;

  // ─── اختصارات موديول الموردين وفواتير الشراء ──────────────
  // كل الأدوار عندها الموديول. الفرق إن المندوب بيشوف حسابه هو بس مع
  // المورد، وفواتيره هو بس (السيرفر بيفلتر).

  /// قائمة الموردين وكشف حساب المورد.
  bool get canViewSuppliers =>
      has(AppPermissions.suppliersView) || canManageSuppliers;

  /// إضافة/تعديل/حذف مورد، والدفعات المباشرة، وتعديل فاتورة، وتأكيد مسودة.
  /// المندوب بيعدّل ويحذف اللي هو ضافه بس (السيرفر بيرجع 404 لغيره).
  bool get canManageSuppliers => has(AppPermissions.suppliersFullAccess);

  /// قائمة فواتير الشراء وتفاصيلها.
  bool get canViewPurchaseInvoices =>
      has(AppPermissions.purchaseInvoicesView) || canManagePurchaseInvoices;

  /// إنشاء فاتورة، ودفعة على فاتورة، وحذف فاتورة.
  bool get canManagePurchaseInvoices =>
      has(AppPermissions.purchaseInvoicesFullAccess);

  /// كروت ملخص الفواتير (`summary`) أرقام الشركة كلها — 403 للمندوب.
  bool get canViewPurchaseInvoicesSummary =>
      canViewPurchaseInvoices && !isRepresentative;

  /// اختيار صاحب الفاتورة والفلترة بالمندوب (الأدمن بس). المندوب السيرفر
  /// بيتجاهل `representativeId` لو اتبعت.
  bool get canAssignPurchaseRepresentative => !isRepresentative;

  // ─── اختصارات موديول المخازن والمنتجات ────────────────────
  // كل الأدوار عندها الموديول. المندوب: المخازن والجرد متفلترين على
  // نشاطه، والمنتجات والتصنيفات مش متفلترة.

  /// ملخص المخازن وتفاصيلها والجرد والتنبيهات.
  bool get canViewWarehouses =>
      has(AppPermissions.warehousesView) || has(AppPermissions.warehousesFullAccess);

  /// إضافة/تعديل/حذف مخزن. المندوب السيرفر بيرجعله 403 حتى لو معاه
  /// الصلاحية، فبتتخفي عنه.
  bool get canManageWarehouses =>
      has(AppPermissions.warehousesFullAccess) && !isRepresentative;

  /// أرقام المندوب في المخازن: المشتريات والمبيعات والربح نشاطه هو، بس
  /// المتاح والقيمة أرقام المخزن كله — فـ "المشتريات = المبيعات + المتاح"
  /// مش لازم تتحقق، ونسبة البيع (progress) مبتتعرضش له.
  bool get isInventoryScopedToRepresentative => isRepresentative;

  /// قائمة المنتجات وتفاصيلها والتصنيفات.
  bool get canViewProducts =>
      has(AppPermissions.productsView) || canManageProducts;

  /// إضافة/تعديل/حذف منتج أو تصنيف.
  bool get canManageProducts => has(AppPermissions.productsFullAccess);

  /// الفصل المالي: المندوب بياخد 403.
  bool get canViewFinancialSeparation => canViewTreasury && !isRepresentative;

  /// فلتر المندوب في المصروفات والإيرادات واختياره في الفورم. المندوب
  /// السيرفر بيسجّل باسمه تلقائياً.
  bool get canAssignFinanceRepresentative => !isRepresentative;

  /// تعديل/حذف حركة خزنة أو سند حسب مصدره. **لازم** كمان `canEdit` /
  /// `canDelete` من السيرفر يبقوا `true` — دول مش بيراعوا دور المستخدم.
  bool canChangeTreasuryEntry(TreasuryReferenceType type) => switch (type) {
        TreasuryReferenceType.other ||
        TreasuryReferenceType.expense ||
        TreasuryReferenceType.revenue =>
          canManageVouchers,
        TreasuryReferenceType.supplierPayment =>
          canManageVouchers && canManageSuppliers,
        TreasuryReferenceType.subAccountTransfer => canManageSubAccounts,
        TreasuryReferenceType.installment => canManageClients,
        TreasuryReferenceType.shareholderCapitalAdjustment ||
        TreasuryReferenceType.companyCapitalAdjustment =>
          canManageShareholders && !isRepresentative,
        TreasuryReferenceType.transferIn ||
        TreasuryReferenceType.transferOut ||
        TreasuryReferenceType.representativeCommissionPayout =>
          canManageTreasury && !isRepresentative,
        _ => false,
      };

  /// أنواع الأطراف المتاحة في السند اليدوي الجديد.
  ///
  /// المندوب: من غير مساهم ولا مندوب. المحاسب: من غير مساهم ولا حساب
  /// فرعي. المساهم كمان محتاج `Shareholders.FullAccess`.
  List<TreasuryPartyType> get voucherPartyTypes => [
        TreasuryPartyType.other,
        TreasuryPartyType.customer,
        TreasuryPartyType.supplier,
        if (!isRepresentative) TreasuryPartyType.representative,
        if (!isAccountant && canManageSubAccounts) TreasuryPartyType.subAccount,
        if (!isRepresentative && !isAccountant && canManageShareholders)
          TreasuryPartyType.shareholder,
      ];
}
