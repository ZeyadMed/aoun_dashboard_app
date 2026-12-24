import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../models/supplier_model.dart';
import '../../../../shared/supplier_stat_tile.dart';
import '../logic/suppliers_list_bloc.dart';

/// 3 كروت فوق الليستة: إجمالي المشتريات، والمدفوع، والمتبقي (أحمر لو
/// أكبر من 0). للمندوب تحتهم "حسابك أنت".
class SuppliersSummaryCards extends StatelessWidget {
  const SuppliersSummaryCards({super.key});

  @override
  Widget build(BuildContext context) {
    final isRepresentative = getIt<PermissionsService>().isRepresentative;

    return BlocBuilder<SuppliersListBloc, PagedState<SupplierListItem>>(
      builder: (context, _) {
        final summary = context.read<SuppliersListBloc>().summary;
        if (summary == null) return const SizedBox.shrink();
        final remaining = summary.totalRemaining;

        return Padding(
          padding: EdgeInsets.only(bottom: 4.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SupplierStatsGrid(
                tabletColumns: 3,
                wideLast: true,
                tiles: [
                  SupplierStatTile(
                    label: 'suppliers.total_purchases'.tr(),
                    value: AppFormat.money(summary.totalPurchases),
                    icon: Icons.shopping_cart_outlined,
                  ),
                  SupplierStatTile(
                    label: 'suppliers.total_paid'.tr(),
                    value: AppFormat.money(summary.totalPaid),
                    icon: Icons.check_circle_outline,
                    color: AppColors.success,
                  ),
                  SupplierStatTile(
                    label: 'suppliers.total_remaining'.tr(),
                    value: AppFormat.money(remaining),
                    icon: Icons.account_balance_wallet_outlined,
                    color: remaining > 0 ? AppColors.error : AppColors.success,
                    emphasized: true,
                  ),
                ],
              ),
              if (isRepresentative) ...[
                SizedBox(height: 6.h),
                Text(
                  'suppliers.your_account'.tr(),
                  style: AppTextTheme.caption.copyWith(
                    color: AppColors.mainAppColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
