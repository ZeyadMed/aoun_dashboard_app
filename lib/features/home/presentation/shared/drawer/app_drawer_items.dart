import 'package:flutter/material.dart';

import '../../../../../core/permissions/permissions.dart';
import '../../../../../core/router/app_router.dart';

/// عنصر في المنيو.
class AppDrawerItem {
  const AppDrawerItem({
    required this.icon,
    required this.labelKey,
    required this.route,
  });

  final IconData icon;

  /// مفتاح ترجمة.
  final String labelKey;
  final String route;

  /// العناصر اللي المستخدم الحالي يقدر يفتحها، بالترتيب.
  static List<AppDrawerItem> visibleFor(PermissionsService p) => [
        const AppDrawerItem(
          icon: Icons.dashboard_outlined,
          labelKey: 'drawer.home',
          route: AppRouter.home,
        ),
        if (p.canViewClients)
          const AppDrawerItem(
            icon: Icons.people_alt_outlined,
            labelKey: 'drawer.clients',
            route: AppRouter.clients,
          ),
        if (p.canViewContracts)
          const AppDrawerItem(
            icon: Icons.receipt_long_outlined,
            labelKey: 'drawer.contracts',
            route: AppRouter.contracts,
          ),
        if (p.canViewDashboard)
          const AppDrawerItem(
            icon: Icons.event_note_outlined,
            labelKey: 'drawer.due_installments',
            route: AppRouter.dueInstallments,
          ),
        if (p.canViewClientOrders)
          const AppDrawerItem(
            icon: Icons.shopping_bag_outlined,
            labelKey: 'drawer.client_orders',
            route: AppRouter.clientOrders,
          ),
        if (p.canViewBlacklist)
          const AppDrawerItem(
            icon: Icons.gpp_maybe_outlined,
            labelKey: 'drawer.blacklist',
            route: AppRouter.clientsBlacklist,
          ),
        if (p.canViewMyStatement)
          const AppDrawerItem(
            icon: Icons.account_balance_wallet_outlined,
            labelKey: 'drawer.my_account',
            route: AppRouter.myAccount,
          ),
        if (p.canManageRepresentatives)
          const AppDrawerItem(
            icon: Icons.badge_outlined,
            labelKey: 'drawer.representatives',
            route: AppRouter.representatives,
          ),
        if (p.canViewRepresentativeTreasuries)
          const AppDrawerItem(
            icon: Icons.savings_outlined,
            labelKey: 'drawer.representatives_treasuries',
            route: AppRouter.representativesTreasuries,
          ),
        if (p.canViewCommissionPayouts)
          const AppDrawerItem(
            icon: Icons.receipt_outlined,
            labelKey: 'drawer.commission_payouts',
            route: AppRouter.commissionPayouts,
          ),
        if (p.canViewRepresentativeRequests)
          const AppDrawerItem(
            icon: Icons.inbox_outlined,
            labelKey: 'drawer.representative_requests',
            route: AppRouter.representativeRequests,
          ),
        if (p.canViewTreasury) ...const [
          AppDrawerItem(
            icon: Icons.account_balance_outlined,
            labelKey: 'drawer.treasuries',
            route: AppRouter.treasuries,
          ),
          AppDrawerItem(
            icon: Icons.swap_vert_rounded,
            labelKey: 'drawer.treasury_operations',
            route: AppRouter.treasuryOperations,
          ),
          AppDrawerItem(
            icon: Icons.compare_arrows_rounded,
            labelKey: 'drawer.treasury_transfers',
            route: AppRouter.treasuryTransfers,
          ),
          AppDrawerItem(
            icon: Icons.receipt_outlined,
            labelKey: 'drawer.vouchers',
            route: AppRouter.vouchers,
          ),
          AppDrawerItem(
            icon: Icons.payments_outlined,
            labelKey: 'drawer.finance',
            route: AppRouter.finance,
          ),
          AppDrawerItem(
            icon: Icons.insights_outlined,
            labelKey: 'drawer.monthly_profits',
            route: AppRouter.monthlyProfits,
          ),
        ],
        if (p.canViewSubAccounts)
          const AppDrawerItem(
            icon: Icons.account_tree_outlined,
            labelKey: 'drawer.sub_accounts',
            route: AppRouter.subAccounts,
          ),
        if (p.canViewShareholders)
          const AppDrawerItem(
            icon: Icons.groups_outlined,
            labelKey: 'drawer.shareholders',
            route: AppRouter.shareholders,
          ),
        if (p.canViewSuppliers)
          const AppDrawerItem(
            icon: Icons.local_shipping_outlined,
            labelKey: 'drawer.suppliers',
            route: AppRouter.suppliers,
          ),
        if (p.canViewPurchaseInvoices)
          const AppDrawerItem(
            icon: Icons.receipt_long_outlined,
            labelKey: 'drawer.purchase_invoices',
            route: AppRouter.purchaseInvoices,
          ),
        if (p.canViewWarehouses) ...const [
          AppDrawerItem(
            icon: Icons.warehouse_outlined,
            labelKey: 'drawer.warehouses',
            route: AppRouter.warehouses,
          ),
          AppDrawerItem(
            icon: Icons.fact_check_outlined,
            labelKey: 'drawer.inventory',
            route: AppRouter.inventory,
          ),
          AppDrawerItem(
            icon: Icons.notifications_active_outlined,
            labelKey: 'drawer.stock_alerts',
            route: AppRouter.stockAlerts,
          ),
        ],
        if (p.canViewProducts) ...const [
          AppDrawerItem(
            icon: Icons.inventory_2_outlined,
            labelKey: 'drawer.products',
            route: AppRouter.products,
          ),
          AppDrawerItem(
            icon: Icons.category_outlined,
            labelKey: 'drawer.categories',
            route: AppRouter.categories,
          ),
        ],
        if (p.canViewFinancialSeparation)
          const AppDrawerItem(
            icon: Icons.pie_chart_outline,
            labelKey: 'drawer.financial_separation',
            route: AppRouter.financialSeparation,
          ),
        if (p.canManageAppUsers)
          const AppDrawerItem(
            icon: Icons.manage_accounts_outlined,
            labelKey: 'drawer.app_users',
            route: AppRouter.appUsers,
          ),
        if (p.canViewBalanceCheck)
          const AppDrawerItem(
            icon: Icons.balance_outlined,
            labelKey: 'drawer.balance_check',
            route: AppRouter.balanceCheck,
          ),
      ];
}
