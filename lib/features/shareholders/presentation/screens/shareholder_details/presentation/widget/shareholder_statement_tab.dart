import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../models/statement_models.dart';
import '../../../../shared/month_grouping.dart';
import '../../../../shared/report_sliver.dart';
import '../logic/shareholder_statement_bloc.dart';
import 'statement_entry_tile.dart';
import 'statement_filters.dart';
import 'statement_totals.dart';

/// تبويب كشف الحساب: الفلاتر، و6 كروت إجماليات، والحركات مجمّعة بالشهر.
class ShareholderStatementTab extends StatelessWidget {
  const ShareholderStatementTab({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ShareholderStatementBloc, ShareholderStatementState>(
      builder: (context, state) {
        final bloc = context.read<ShareholderStatementBloc>();
        final statement = state.data;
        final entries =
            statement?.entries.data ?? const <ShareholderStatementEntry>[];
        final rows = groupByMonth(entries, (e) => e.date);

        return SliverMainAxisGroup(
          slivers: [
            const SliverToBoxAdapter(child: StatementFilters()),
            if (statement != null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.only(bottom: 12.h),
                  child: StatementTotals(statement: statement),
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
              itemBuilder: (context, index) => switch (rows[index]) {
                MonthHeaderRow(:final month) => MonthHeader(month: month),
                MonthItemRow(:final item) => StatementEntryTile(entry: item),
              },
            ),
          ],
        );
      },
    );
  }
}
