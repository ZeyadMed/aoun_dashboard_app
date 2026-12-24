import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../models/statement_models.dart';
import '../../../../shared/month_grouping.dart';
import '../../../../shared/period_filter_chip.dart';
import '../../../../shared/report_sliver.dart';
import '../logic/company_statement_bloc.dart';
import 'company_entry_tile.dart';
import 'company_statement_header.dart';

/// الـ Header، وفلتر الفترة، والحركات مجمّعة بالشهر.
class CompanyStatementBody extends StatelessWidget {
  const CompanyStatementBody({super.key});

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<CompanyStatementBloc>()
      ..add(const LoadReportEvent(reset: false));
    await bloc.stream.firstWhere((s) => s.status != Status.loading);
  }

  @override
  Widget build(BuildContext context) {
    final pad = context.contentHorizontalPadding(16.w);
    final canEdit = getIt<PermissionsService>().canEditShareholders;

    return BlocBuilder<CompanyStatementBloc, CompanyStatementState>(
      builder: (context, state) {
        final bloc = context.read<CompanyStatementBloc>();
        final statement = state.data;
        final entries =
            statement?.entries.data ?? const <CompanyStatementEntry>[];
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
                  padding: EdgeInsets.fromLTRB(pad, 8.h, pad, 96.h),
                  sliver: SliverMainAxisGroup(
                    slivers: [
                      if (statement != null)
                        SliverToBoxAdapter(
                          child: CompanyStatementHeader(statement: statement),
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
                          MonthItemRow(:final item) => CompanyEntryTile(
                            entry: item,
                            canEdit: canEdit,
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
