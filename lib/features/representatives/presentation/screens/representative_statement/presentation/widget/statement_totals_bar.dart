import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/representative_statement_model.dart';
import '../../../../shared/representative_badges.dart';
import '../logic/representative_statement_bloc.dart';

/// شريط ثابت تحت فيه أهم المجاميع (مجموع كل الصفحات من غير الملغية)،
/// والضغط عليه بيفتح كل المجاميع في BottomSheet.
class StatementTotalsBar extends StatelessWidget {
  const StatementTotalsBar({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<RepresentativeStatementBloc,
        RepresentativeStatementState, (StatementTotals?, bool)>(
      selector: (state) => (
        state.data?.totals,
        state.data?.representative.id == 0,
      ),
      builder: (context, selected) {
        final (totals, isManagement) = selected;
        if (totals == null) return const SizedBox.shrink();

        return Material(
          color: AppColors.bgSecondary,
          elevation: 8,
          child: InkWell(
            onTap: () => _TotalsSheet.show(context, totals, isManagement),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                child: Row(
                  children: [
                    Expanded(
                      child: _Total(
                        label: 'representatives.totals_sale'.tr(),
                        value: totals.saleAmount,
                      ),
                    ),
                    Expanded(
                      child: _Total(
                        label: 'representatives.totals_paid'.tr(),
                        value: totals.paidAmount,
                        color: AppColors.success,
                      ),
                    ),
                    Expanded(
                      child: _Total(
                        label: 'representatives.totals_remaining'.tr(),
                        value: totals.remainingAmount,
                        color: AppColors.warning,
                      ),
                    ),
                    Icon(
                      Icons.keyboard_arrow_up_rounded,
                      size: 22.sp,
                      color: AppColors.textHint,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({
    required this.label,
    required this.value,
    this.color,
  });

  final String label;
  final num value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? AppColors.textPrimary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            AppFormat.number(value),
            maxLines: 1,
            style: AppTextTheme.body2.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}

/// كل المجاميع.
abstract final class _TotalsSheet {
  static Future<void> show(
    BuildContext context,
    StatementTotals t,
    bool isManagement,
  ) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppSheetHeader(
              title: 'representatives.totals_title'.tr(),
              subtitle: 'representatives.totals_sub'.tr(),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsetsDirectional.fromSTEB(16.w, 0, 16.w, 24.h),
                child: AppInfoCard(
                  rows: [
                    AppInfoRowData(
                      Icons.description_outlined,
                      'representatives.totals_contracts'.tr(),
                      AppFormat.integer(t.contractsCount),
                    ),
                    AppInfoRowData(
                      Icons.inventory_2_outlined,
                      'representatives.totals_quantity'.tr(),
                      AppFormat.integer(t.quantity),
                    ),
                    AppInfoRowData(
                      Icons.point_of_sale_outlined,
                      'representatives.totals_sale'.tr(),
                      AppFormat.money(t.saleAmount),
                    ),
                    AppInfoRowData(
                      Icons.price_change_outlined,
                      'representatives.total_cost'.tr(),
                      AppFormat.money(t.cost),
                    ),
                    AppInfoRowData(
                      Icons.trending_up,
                      'representatives.total_profit'.tr(),
                      AppFormat.money(t.profit),
                      valueColor: signedColor(t.profit),
                    ),
                    AppInfoRowData(
                      Icons.payments_outlined,
                      'representatives.totals_paid'.tr(),
                      AppFormat.money(t.paidAmount),
                    ),
                    AppInfoRowData(
                      Icons.hourglass_bottom,
                      'representatives.totals_remaining'.tr(),
                      AppFormat.money(t.remainingAmount),
                    ),
                    AppInfoRowData(
                      Icons.warning_amber_rounded,
                      'representatives.totals_overdue'.tr(),
                      '${AppFormat.money(t.overdueAmount)} · '
                          '${'representatives.overdue_badge'.tr(namedArgs: {'count': '${t.overdueInstallmentsCount}'})}',
                      valueColor:
                          t.overdueAmount > 0 ? AppColors.error : null,
                    ),
                    AppInfoRowData(
                      Icons.check_circle_outline,
                      'representatives.collected_profit'.tr(),
                      AppFormat.money(t.collectedProfit),
                    ),
                    AppInfoRowData(
                      Icons.pending_outlined,
                      'representatives.remaining_profit'.tr(),
                      AppFormat.money(t.remainingProfit),
                    ),
                    if (!isManagement) ...[
                      AppInfoRowData(
                        Icons.savings_outlined,
                        'representatives.contract_commission_full'.tr(),
                        AppFormat.money(t.representativeCommission),
                      ),
                      AppInfoRowData(
                        Icons.savings,
                        'representatives.contract_commission_earned'.tr(),
                        AppFormat.money(t.commission),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      );
}
