import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../shared/supplier_stat_tile.dart';
import '../logic/purchase_invoices_summary_bloc.dart';

/// كروت الملخص (للأدمن بس): المشتريات، والمدفوع، والمستحق، وفواتير الشهر.
class PurchaseInvoicesSummaryCards extends StatelessWidget {
  const PurchaseInvoicesSummaryCards({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PurchaseInvoicesSummaryBloc, PurchaseInvoicesSummaryState>(
      builder: (context, state) {
        final summary = state.data;
        if (summary == null) return const SizedBox.shrink();
        final outstanding = summary.totalOutstanding;

        return Padding(
          padding: EdgeInsets.only(bottom: 4.h),
          child: SupplierStatsGrid(
            tiles: [
              SupplierStatTile(
                label: 'purchase_invoices.total_purchases'.tr(),
                value: AppFormat.money(summary.totalPurchases),
                icon: Icons.shopping_cart_outlined,
              ),
              SupplierStatTile(
                label: 'purchase_invoices.total_paid'.tr(),
                value: AppFormat.money(summary.totalPaid),
                icon: Icons.check_circle_outline,
                color: AppColors.success,
              ),
              SupplierStatTile(
                label: 'purchase_invoices.total_outstanding'.tr(),
                value: AppFormat.money(outstanding),
                icon: Icons.account_balance_wallet_outlined,
                color: outstanding > 0 ? AppColors.error : AppColors.success,
                emphasized: true,
              ),
              SupplierStatTile(
                label: 'purchase_invoices.this_month'.tr(),
                value: AppFormat.integer(summary.invoicesThisMonth),
                icon: Icons.calendar_month_outlined,
                color: AppColors.info,
              ),
            ],
          ),
        );
      },
    );
  }
}
