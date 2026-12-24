import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/monthly_profits_model.dart';
import '../logic/monthly_profits_bloc.dart';
import 'profits_balances_section.dart';
import 'profits_common.dart';
import 'profits_month_card.dart';
import 'profits_net_chart.dart';
import 'profits_summary_grid.dart';
import 'profits_treasury_cards.dart';

/// جسم الشاشة: تحميل / خطأ / المحتوى مع السحب للتحديث.
class MonthlyProfitsBody extends StatelessWidget {
  const MonthlyProfitsBody({super.key, required this.isRepresentative});

  final bool isRepresentative;

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<MonthlyProfitsBloc>()
      ..add(const LoadMonthlyProfitsEvent());
    await bloc.stream.firstWhere((s) => s.status != Status.loading);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MonthlyProfitsBloc, MonthlyProfitsState>(
      builder: (context, state) {
        final data = state.data;
        if (data == null) {
          if (state.status == Status.failure) {
            return AppErrorView(
              message: state.errorMessage ?? 'common.error'.tr(),
              onRetry: () => context.read<MonthlyProfitsBloc>().add(
                const LoadMonthlyProfitsEvent(),
              ),
            );
          }
          return const AppLoadingListView(itemCount: 5, height: 110);
        }

        return Column(
          children: [
            // تغيير الفلتر أو التحديث: البيانات القديمة بتفضل ومؤشر فوق.
            if (state.status == Status.loading)
              const LinearProgressIndicator(minHeight: 2),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => _refresh(context),
                child: _Content(data: data, isRepresentative: isRepresentative),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.data, required this.isRepresentative});

  final MonthlyProfits data;
  final bool isRepresentative;

  @override
  Widget build(BuildContext context) {
    final months = data.salesMonths;
    final total = data.salesTotal;
    final hasChartData = months.any((m) => m.netProfit != 0);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsetsDirectional.fromSTEB(
        context.contentHorizontalPadding(16.w),
        12.h,
        context.contentHorizontalPadding(16.w),
        32.h,
      ),
      children: [
        ProfitsTreasuryCards(
          treasuries: data.treasuries,
          isRepresentative: isRepresentative,
        ),
        if (!isRepresentative) ...[
          SizedBox(height: 10.h),
          ProfitsBalancesSection(treasuries: data.treasuries),
        ],
        ProfitsSectionTitle(title: 'profits.summary_title'.tr()),
        ProfitsSummaryGrid(summary: data.summary),
        if (hasChartData) ...[
          ProfitsSectionTitle(title: 'profits.chart_title'.tr()),
          ProfitsNetChart(months: months),
        ],
        ProfitsSectionTitle(title: 'profits.months_title'.tr()),
        for (final m in months) ...[
          ProfitsMonthCard(
            // السنة في المفتاح عشان حالة الفتح تتصفّر لما السنة تتغيّر.
            key: ValueKey('${data.year}-${m.month}'),
            sales: m,
            distribution: data.distributionOf(m.month),
            isRepresentative: isRepresentative,
          ),
          SizedBox(height: 8.h),
        ],
        if (total != null)
          ProfitsMonthCard(
            key: ValueKey('${data.year}-total'),
            sales: total,
            distribution: data.distributionTotal,
            isRepresentative: isRepresentative,
            isTotal: true,
          ),
      ],
    );
  }
}
