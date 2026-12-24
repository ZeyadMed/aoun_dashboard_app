import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../suppliers/presentation/shared/supplier_stat_tile.dart';
import '../../../../../models/statement_models.dart';
import '../../../../shared/month_grouping.dart';
import '../../../../shared/period_filter_chip.dart';
import '../../../../shared/report_sliver.dart';
import '../logic/classification_statement_bloc.dart';
import 'classification_entry_tile.dart';

/// اسم التصنيف والإجماليات، وفلتر الفترة، والحركات مجمّعة بالشهر.
class ClassificationStatementBody extends StatelessWidget {
  const ClassificationStatementBody({super.key});

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<ClassificationStatementBloc>()
      ..add(const LoadReportEvent(reset: false));
    await bloc.stream.firstWhere((s) => s.status != Status.loading);
  }

  @override
  Widget build(BuildContext context) {
    final pad = context.contentHorizontalPadding(16.w);
    return BlocBuilder<
      ClassificationStatementBloc,
      ClassificationStatementState
    >(
      builder: (context, state) {
        final bloc = context.read<ClassificationStatementBloc>();
        final statement = state.data;
        final entries =
            statement?.entries.data ?? const <ClassificationStatementEntry>[];
        final rows = groupByMonth(entries, (e) => e.date);

        return RefreshIndicator.adaptive(
          onRefresh: () => _refresh(context),
          child: NotificationListener<ScrollNotification>(
            onNotification: (n) => loadMoreOnScroll(
              n,
              hasMore: bloc.hasMore,
              status: state.status,
              loadMore: () => bloc.add(const LoadMoreReportEvent()),
            ),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(pad, 8.h, pad, 24.h),
                  sliver: SliverMainAxisGroup(
                    slivers: [
                      if (statement != null)
                        SliverToBoxAdapter(
                          child: _Header(statement: statement),
                        ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: PeriodFilterChip(
                              period: bloc.filter,
                              onChanged: (p) => bloc.add(
                                ChangeReportFilterEvent<StatementPeriod>(p),
                              ),
                            ),
                          ),
                        ),
                      ),
                      ReportSliver(
                        status: state.status,
                        errorMessage: state.errorMessage,
                        itemCount: rows.length,
                        hasMore: bloc.hasMore,
                        onRetry: () => bloc.add(const LoadReportEvent()),
                        onLoadMore: () => bloc.add(const LoadMoreReportEvent()),
                        emptyTitle: 'shareholders.no_entries_title'.tr(),
                        emptySubtitle: 'shareholders.no_entries_sub'.tr(),
                        emptyIcon: Icons.receipt_long_outlined,
                        itemBuilder: (context, i) => switch (rows[i]) {
                          MonthHeaderRow(:final month) => MonthHeader(
                            month: month,
                          ),
                          MonthItemRow(:final item) => ClassificationEntryTile(
                            entry: item,
                          ),
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.statement});

  final ClassificationStatement statement;

  @override
  Widget build(BuildContext context) {
    final s = statement;
    final notes = s.classification.notes;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10.h,
      children: [
        Row(
          children: [
            Icon(
              Icons.label_outline_rounded,
              size: 20.sp,
              color: AppColors.violet,
            ),
            SizedBox(width: 6.w),
            Expanded(
              child: Text(
                s.classification.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.h4,
              ),
            ),
          ],
        ),
        if (notes != null)
          Text(
            notes,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.caption,
          ),
        SupplierStatsGrid(
          tabletColumns: 3,
          wideLast: true,
          tiles: [
            SupplierStatTile(
              label: 'shareholders.total_deposits'.tr(),
              value: AppFormat.money(s.totalDeposits),
              icon: Icons.arrow_downward_rounded,
              color: AppColors.success,
            ),
            SupplierStatTile(
              label: 'shareholders.total_withdrawals'.tr(),
              value: AppFormat.money(s.totalWithdrawals),
              icon: Icons.arrow_upward_rounded,
              color: AppColors.error,
            ),
            SupplierStatTile(
              label: 'shareholders.net_balance'.tr(),
              value: AppFormat.money(s.netBalance),
              icon: Icons.account_balance_wallet_outlined,
              emphasized: true,
            ),
          ],
        ),
      ],
    );
  }
}
