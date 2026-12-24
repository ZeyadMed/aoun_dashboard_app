import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../data/balance_check_model_request.dart';
import 'balance_widgets.dart';

/// تبويب الأصول: الخزن، مستحقات العملاء، المخزون، الحسابات الفرعية.
class BalanceAssetsTab extends StatelessWidget {
  const BalanceAssetsTab({
    super.key,
    required this.assets,
    required this.onRefresh,
  });

  final BalanceAssets assets;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final r = assets.receivables;

    return BalanceTabList(
      onRefresh: onRefresh,
      totalTitle: 'home.balance.total_assets'.tr(),
      total: assets.total,
      sections: [
        BalanceSection(
          icon: Icons.account_balance_outlined,
          title: 'home.balance.treasuries'.tr(),
          total: assets.treasuriesTotal,
          lines: [
            for (final t in assets.treasuries)
              BalanceLine(title: t.name, subtitle: t.type.label, amount: t.balance),
          ],
        ),
        BalanceSection(
          icon: Icons.request_quote_outlined,
          title: 'home.balance.receivables'.tr(),
          total: r.amount,
          subtitle: 'home.balance.receivables_sub'.tr(
            namedArgs: {
              'contracts': AppFormat.integer(r.contractsCount),
              'installments': AppFormat.integer(r.installmentsCount),
            },
          ),
          lines: const [],
        ),
        BalanceSection(
          icon: Icons.warehouse_outlined,
          title: 'home.balance.inventory'.tr(),
          total: assets.inventoryTotal,
          lines: [
            for (final w in assets.warehouses)
              BalanceLine(
                title: w.name,
                subtitle: 'home.balance.warehouse_line'.tr(
                  namedArgs: {'quantity': AppFormat.number(w.quantity)},
                ),
                amount: w.value,
              ),
          ],
        ),
        BalanceSection(
          icon: Icons.badge_outlined,
          title: 'home.balance.sub_accounts'.tr(),
          total: assets.subAccountsTotal,
          lines: [
            for (final a in assets.subAccounts)
              BalanceLine(title: a.name, amount: a.balance),
          ],
        ),
      ],
    );
  }
}
