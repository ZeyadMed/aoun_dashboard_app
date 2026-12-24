import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/representative_model.dart';
import '../../../../shared/commission_payout_sheet.dart';
import '../../../../shared/logic/sub_treasuries_bloc.dart';
import '../../../../shared/representative_badges.dart';
import '../../../../shared/representative_treasury_card.dart';

/// تبويب الملخص (من `sub-treasuries`): الرصيد الحقيقي والعمولة، والمبيعات
/// والتكلفة والربح، وعمولة الإيرادات والمصروفات.
class RepresentativeSummaryTab extends StatelessWidget {
  const RepresentativeSummaryTab({super.key, required this.representative});

  final Representative representative;

  @override
  Widget build(BuildContext context) {
    final horizontal = context.contentHorizontalPadding(16.w);

    return SliverPadding(
      padding: EdgeInsetsDirectional.fromSTEB(horizontal, 16.h, horizontal, 0),
      sliver: SliverToBoxAdapter(
        child: BlocBuilder<SubTreasuriesBloc, SubTreasuriesState>(
          builder: (context, state) {
            final t = context.read<SubTreasuriesBloc>().of(representative.id);

            if (t == null) {
              return switch (state.status) {
                Status.failure => AppErrorView(
                    message: state.errorMessage ?? 'common.error'.tr(),
                    onRetry: () => context
                        .read<SubTreasuriesBloc>()
                        .add(const LoadSubTreasuriesEvent()),
                  ),
                Status.success => AppEmptyView(
                    title: 'representatives.no_treasury_title'.tr(),
                    subtitle: 'representatives.no_treasury_sub'.tr(),
                    icon: Icons.account_balance_wallet_outlined,
                  ),
                _ => Padding(
                    padding: EdgeInsets.symmetric(vertical: 40.h),
                    child: const Center(
                      child: CircularProgressIndicator.adaptive(),
                    ),
                  ),
              };
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                RepresentativeTreasuryCard(
                  treasury: t,
                  title: 'representatives.treasury_and_commission'.tr(),
                  onPay: getIt<PermissionsService>().canPayCommission
                      ? () => CommissionPayoutSheet.show(
                            context,
                            representativeId: t.representativeId,
                            representativeName: representative.fullName,
                            outstanding: t.outstandingCommission,
                          )
                      : null,
                ),
                SizedBox(height: 12.h),
                RepresentativeStatGrid(
                  tiles: [
                    RepresentativeStatTile(
                      label: 'representatives.total_sales'.tr(),
                      value: AppFormat.money(t.totalSales),
                      icon: Icons.point_of_sale_outlined,
                      color: AppColors.info,
                    ),
                    RepresentativeStatTile(
                      label: 'representatives.total_cost'.tr(),
                      value: AppFormat.money(t.totalCost),
                      icon: Icons.inventory_2_outlined,
                      color: AppColors.textSecondary,
                    ),
                    RepresentativeStatTile(
                      label: 'representatives.total_profit'.tr(),
                      value: AppFormat.money(t.totalProfit),
                      icon: Icons.trending_up,
                      color: signedColor(t.totalProfit, positive: AppColors.success),
                    ),
                    RepresentativeStatTile(
                      label: 'representatives.revenue_commission'.tr(),
                      value: AppFormat.money(t.revenueCommission),
                      icon: Icons.add_circle_outline,
                      color: AppColors.success,
                    ),
                    RepresentativeStatTile(
                      label: 'representatives.expense_commission'.tr(),
                      value: AppFormat.money(t.expenseCommission),
                      icon: Icons.remove_circle_outline,
                      color: AppColors.error,
                    ),
                    RepresentativeStatTile(
                      label: 'representatives.last_activity'.tr(),
                      value: AppFormat.date(t.lastActivityDate),
                      icon: Icons.history,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
