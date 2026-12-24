import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../suppliers/presentation/shared/supplier_stat_tile.dart';
import '../../../../../models/statement_models.dart';
import '../../../../shared/shareholder_styles.dart';

/// 6 كروت إجماليات (جوه فترة التاريخ بس): إيداعات، وسحوبات، وأرباح
/// مرسملة، وأرباح موزعة، وصافي رأس المال، وربح معلّق.
class StatementTotals extends StatelessWidget {
  const StatementTotals({super.key, required this.statement});

  final ShareholderStatement statement;

  @override
  Widget build(BuildContext context) {
    final s = statement;
    return SupplierStatsGrid(
      tabletColumns: 3,
      tiles: [
        SupplierStatTile(
          label: 'shareholders.total_deposits'.tr(),
          value: AppFormat.money(s.totalCapitalDeposited),
          icon: Icons.arrow_downward_rounded,
          color: AppColors.success,
        ),
        SupplierStatTile(
          label: 'shareholders.total_withdrawals'.tr(),
          value: AppFormat.money(s.totalCapitalWithdrawn),
          icon: Icons.arrow_upward_rounded,
          color: AppColors.error,
        ),
        SupplierStatTile(
          label: 'shareholders.total_capitalized'.tr(),
          value: AppFormat.money(s.totalProfitCapitalized),
          icon: Icons.star_rounded,
          color: AppColors.violet,
        ),
        SupplierStatTile(
          label: 'shareholders.total_distributed'.tr(),
          value: AppFormat.money(s.totalProfitDistributed),
          icon: Icons.payments_outlined,
          color: AppColors.info,
        ),
        SupplierStatTile(
          label: 'shareholders.net_capital'.tr(),
          value: AppFormat.money(s.netCapitalBalance),
          icon: Icons.account_balance_wallet_outlined,
          emphasized: true,
        ),
        SupplierStatTile(
          label: 'shareholders.accrued_profit'.tr(),
          value: AppFormat.money(s.accruedProfit),
          icon: Icons.hourglass_bottom_rounded,
          color: profitColor(s.accruedProfit),
        ),
      ],
    );
  }
}
