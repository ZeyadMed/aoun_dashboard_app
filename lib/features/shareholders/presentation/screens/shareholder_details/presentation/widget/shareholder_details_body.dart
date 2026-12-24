import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../representatives/presentation/shared/pinned_tab_bar.dart';
import '../../../../shared/report_sliver.dart';
import '../logic/capital_transactions_bloc.dart';
import '../logic/shareholder_details_bloc.dart';
import '../logic/shareholder_statement_bloc.dart';
import 'capital_transactions_tab.dart';
import 'shareholder_details_header.dart';
import 'shareholder_statement_tab.dart';

/// رقم كل تبويب.
abstract final class ShareholderDetailsTabs {
  const ShareholderDetailsTabs._();

  static const int capital = 0;
  static const int statement = 1;
}

/// `CustomScrollView` واحد فيه الـ Header والتبويبات، والمحتوى تحت بيتغيّر
/// حسب [tab]. تحميل الصفحات من هنا لأن الـ scroll واحد للشاشة كلها.
class ShareholderDetailsBody extends StatelessWidget {
  const ShareholderDetailsBody({
    super.key,
    required this.tab,
    required this.onTabChanged,
  });

  final int tab;
  final ValueChanged<int> onTabChanged;

  Future<void> _refresh(BuildContext context) async {
    final details = context.read<ShareholderDetailsBloc>();
    context.read<CapitalTransactionsBloc>().add(
      const LoadPageEvent(reset: false),
    );
    context.read<ShareholderStatementBloc>().add(
      const LoadReportEvent(reset: false),
    );
    details.add(const LoadShareholderDetailsEvent(silent: true));
    await details.stream.firstWhere((s) => s.status != Status.loading);
  }

  bool _onScroll(BuildContext context, ScrollNotification n) {
    if (tab == ShareholderDetailsTabs.capital) {
      final bloc = context.read<CapitalTransactionsBloc>();
      return loadMoreOnScroll(
        n,
        hasMore: bloc.hasMore,
        status: bloc.state.status,
        loadMore: () => bloc.add(const LoadMorePageEvent()),
      );
    }
    final bloc = context.read<ShareholderStatementBloc>();
    return loadMoreOnScroll(
      n,
      hasMore: bloc.hasMore,
      status: bloc.state.status,
      loadMore: () => bloc.add(const LoadMoreReportEvent()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ShareholderDetailsBloc, ShareholderDetailsState>(
      builder: (context, state) {
        final shareholder = state.data;

        if (shareholder == null) {
          return state.status == Status.failure
              ? AppErrorView(
                  message: state.errorMessage ?? 'common.error'.tr(),
                  onRetry: () => context.read<ShareholderDetailsBloc>().add(
                    const LoadShareholderDetailsEvent(),
                  ),
                )
              : const Center(child: CircularProgressIndicator.adaptive());
        }

        final horizontal = context.contentHorizontalPadding(16.w);
        return RefreshIndicator(
          onRefresh: () => _refresh(context),
          child: NotificationListener<ScrollNotification>(
            onNotification: (n) => _onScroll(context, n),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    horizontal,
                    8.h,
                    horizontal,
                    12.h,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: ShareholderDetailsHeader(shareholder: shareholder),
                  ),
                ),
                PinnedTabBar(
                  onChanged: onTabChanged,
                  tabs: [
                    'shareholders.tab_capital'.tr(),
                    'shareholders.tab_statement'.tr(),
                  ],
                ),
                SliverPadding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    horizontal,
                    12.h,
                    horizontal,
                    24.h,
                  ),
                  sliver: tab == ShareholderDetailsTabs.capital
                      ? CapitalTransactionsTab(shareholder: shareholder)
                      : const ShareholderStatementTab(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
