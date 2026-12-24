import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/profit_settlement_model.dart';
import '../../../../shared/notice_banner.dart';
import '../../../../shared/profit_line_card.dart';
import '../../../../shared/profit_totals_grid.dart';
import '../../../../shared/report_sliver.dart';
import '../logic/profit_preview_bloc.dart';

/// البحث، وكارت الإجماليات وخزنة الأرباح، وسطور المساهمين.
class ProfitDistributionBody extends StatefulWidget {
  const ProfitDistributionBody({super.key});

  @override
  State<ProfitDistributionBody> createState() => _ProfitDistributionBodyState();
}

class _ProfitDistributionBodyState extends State<ProfitDistributionBody> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _filter(String value) => context.read<ProfitPreviewBloc>().add(
    ChangeReportFilterEvent<String>(value),
  );

  Future<void> _refresh() async {
    final bloc = context.read<ProfitPreviewBloc>()
      ..add(const LoadReportEvent(reset: false));
    await bloc.stream.firstWhere((s) => s.status != Status.loading);
  }

  @override
  Widget build(BuildContext context) {
    final pad = context.contentHorizontalPadding(16.w);
    return BlocBuilder<ProfitPreviewBloc, ProfitPreviewState>(
      builder: (context, state) {
        final bloc = context.read<ProfitPreviewBloc>();
        final preview = state.data;
        final lines = preview?.lines.data ?? const <ProfitLine>[];

        return RefreshIndicator.adaptive(
          onRefresh: _refresh,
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
                      if (preview != null)
                        SliverToBoxAdapter(child: _Summary(preview: preview)),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                          child: AppSearchBar(
                            controller: _search,
                            hintText: 'shareholders.search_hint'.tr(),
                            onChanged: _filter,
                            onClear: () {
                              _search.clear();
                              _filter('');
                            },
                          ),
                        ),
                      ),
                      ReportSliver(
                        status: state.status,
                        errorMessage: state.errorMessage,
                        itemCount: lines.length,
                        hasMore: bloc.hasMore,
                        onRetry: () => bloc.add(const LoadReportEvent()),
                        onLoadMore: () => bloc.add(const LoadMoreReportEvent()),
                        emptyTitle: 'shareholders.no_profits_title'.tr(),
                        emptySubtitle: 'shareholders.no_profits_sub'.tr(),
                        emptyIcon: Icons.savings_outlined,
                        itemBuilder: (context, i) =>
                            ProfitLineCard(line: lines[i]),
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

class _Summary extends StatelessWidget {
  const _Summary({required this.preview});

  final ProfitSettlementPreview preview;

  @override
  Widget build(BuildContext context) {
    final p = preview;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10.h,
      children: [
        Row(
          children: [
            Icon(
              Icons.account_balance_outlined,
              size: 18.sp,
              color: AppColors.mainAppColor,
            ),
            SizedBox(width: 6.w),
            Expanded(
              child: Text(
                'shareholders.profits_treasury'.tr(
                  namedArgs: {'name': p.profitsTreasuryName},
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.body2.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        ProfitTotalsGrid(
          totalAmount: p.totalAmount,
          shareholdersShare: p.totalShareholdersShare,
          companyShare: p.totalCompanyShare,
          companyOwnProfit: p.companyOwnProfit,
        ),
        if (!p.hasProfits)
          NoticeBanner(text: 'shareholders.nothing_to_distribute'.tr()),
      ],
    );
  }
}
