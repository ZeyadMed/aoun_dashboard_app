import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../data/balance_check_model_request.dart';
import 'balance_widgets.dart';

/// تبويب الالتزامات: رأس المال، الأرباح الحالية، مستحقات الموردين.
///
/// ⚠️ `companyBalance` مش بيتعرض هنا كبند منفصل — هو نفسه سطر "الشركة"
/// (`id == 0`) جوه رأس المال، ومحسوب أصلاً في `shareholdersCapitalTotal`.
class BalanceObligationsTab extends StatelessWidget {
  const BalanceObligationsTab({
    super.key,
    required this.obligations,
    required this.onRefresh,
  });

  final BalanceObligations obligations;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final p = obligations.profit;

    return BalanceTabList(
      onRefresh: onRefresh,
      totalTitle: 'home.balance.total_obligations'.tr(),
      total: obligations.total,
      sections: [
        BalanceSection(
          icon: Icons.groups_outlined,
          title: 'home.balance.capital'.tr(),
          total: obligations.shareholdersCapitalTotal,
          lines: [
            for (final s in obligations.shareholders)
              BalanceLine(
                title: s.isCompany ? 'home.balance.company'.tr() : s.name,
                amount: s.contributedAmount,
                highlighted: s.isCompany,
                icon: s.isCompany ? Icons.business_outlined : null,
              ),
          ],
        ),
        // المعادلة: ربح العقود + الإيرادات − المصروفات − الموزع − العمولات.
        BalanceSection(
          icon: Icons.savings_outlined,
          title: 'home.balance.current_profit'.tr(),
          total: p.totalProfit,
          lines: [
            BalanceLine(
              title: '+ ${'home.balance.contracts_profit'.tr()}',
              amount: p.grossContractsProfit,
            ),
            BalanceLine(
              title: '+ ${'home.balance.revenues'.tr()}',
              amount: p.revenues,
            ),
            BalanceLine(
              title: '− ${'home.balance.expenses'.tr()}',
              amount: p.expenses,
            ),
            BalanceLine(
              title: '− ${'home.balance.distributed'.tr()}',
              amount: p.distributedProfit,
            ),
            BalanceLine(
              title: '− ${'home.balance.commission'.tr()}',
              amount: p.representativeCommission,
            ),
            BalanceLine(
              title: '= ${'home.balance.profit_total'.tr()}',
              amount: p.totalProfit,
              highlighted: true,
            ),
          ],
        ),
        // للعرض بس: مش جزء من إجمالي الالتزامات.
        if (p.remainingProfit != null)
          BalanceSection(
            icon: Icons.hourglass_bottom_rounded,
            title: 'home.balance.remaining_profit'.tr(),
            total: p.remainingProfit!,
            lines: [
              for (final r in p.remainingByRepresentative)
                BalanceLine(
                  title: r.isManagement
                      ? 'contracts.management'.tr()
                      : r.name,
                  amount: r.amount,
                ),
            ],
          ),
        BalanceSection(
          icon: Icons.local_shipping_outlined,
          title: 'home.balance.supplier_payables'.tr(),
          total: obligations.supplierPayablesTotal,
          lines: [
            for (final s in obligations.suppliers)
              BalanceLine(
                title: s.name,
                subtitle: 'home.balance.invoices_count'.tr(
                  namedArgs: {'count': AppFormat.integer(s.invoicesCount)},
                ),
                amount: s.outstanding,
              ),
          ],
        ),
      ],
    );
  }
}
