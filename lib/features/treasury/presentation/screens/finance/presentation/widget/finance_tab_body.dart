import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/finance_entry_model.dart';
import '../logic/finance_list_bloc.dart';
import 'finance_entry_card.dart';
import 'finance_filters_bar.dart';
import 'finance_total_card.dart';

/// محتوى التبويب كله في scroll واحد: الإجمالي والفلاتر فوق، والليستة تحت
/// بكل حالاتها (تحميل، خطأ، فاضي، صفحات، سحب للتحديث).
class FinanceTabBody extends StatelessWidget {
  const FinanceTabBody({super.key, required this.kind});

  final FinanceKind kind;

  Future<void> _refresh(FinanceListBloc bloc) async {
    bloc.add(const LoadFinanceListEvent(reset: false));
    await bloc.stream.firstWhere((s) => s.status != Status.loading);
  }

  @override
  Widget build(BuildContext context) {
    final horizontal = context.contentHorizontalPadding(16.w);
    final canManage = getIt<PermissionsService>().canManageVouchers;

    return BlocBuilder<FinanceListBloc, FinanceListState>(
      builder: (context, state) {
        final bloc = context.read<FinanceListBloc>();
        final items = state.data?.items.data ?? const <FinanceEntry>[];
        final showFooter =
            items.isNotEmpty &&
            (bloc.hasMore ||
                state.status == Status.isLoadingMore ||
                state.status == Status.isLoadingMoreFailure);

        return RefreshIndicator(
          onRefresh: () => _refresh(bloc),
          child: NotificationListener<ScrollNotification>(
            onNotification: (n) {
              // مش بيعيد المحاولة لوحده بعد الفشل — المستخدم بيدوس الزرار.
              if (n.metrics.extentAfter < 400 &&
                  bloc.hasMore &&
                  state.status == Status.success) {
                bloc.add(const LoadMoreFinanceListEvent());
              }
              return false;
            },
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    horizontal,
                    12.h,
                    horizontal,
                    0,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        FinanceTotalCard(
                          kind: kind,
                          total: state.data?.total,
                          count: state.status == Status.success
                              ? state.data?.items.count
                              : null,
                        ),
                        SizedBox(height: 12.h),
                        FinanceFiltersBar(kind: kind),
                        if (canManage && items.isNotEmpty) ...[
                          SizedBox(height: 6.h),
                          Text(
                            'finance.swipe_hint'.tr(),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextTheme.caption.copyWith(
                              fontSize: 11.sp,
                            ),
                          ),
                        ],
                        SizedBox(height: 10.h),
                      ],
                    ),
                  ),
                ),
                if (items.isEmpty)
                  _emptySliver(context, state, bloc)
                else
                  SliverPadding(
                    padding: EdgeInsetsDirectional.only(
                      start: horizontal,
                      end: horizontal,
                      bottom: 96.h,
                    ),
                    sliver: SliverList.separated(
                      itemCount: items.length + (showFooter ? 1 : 0),
                      separatorBuilder: (_, _) => SizedBox(height: 10.h),
                      itemBuilder: (context, index) {
                        if (index >= items.length) {
                          return LoadMoreIndicator(
                            failed: state.status == Status.isLoadingMoreFailure,
                            onRetry: () =>
                                bloc.add(const LoadMoreFinanceListEvent()),
                          );
                        }
                        return FinanceEntryCard(
                          kind: kind,
                          entry: items[index],
                          canManage: canManage,
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _emptySliver(
    BuildContext context,
    FinanceListState state,
    FinanceListBloc bloc,
  ) {
    return switch (state.status) {
      Status.initial || Status.loading => const SliverFillRemaining(
        child: AppLoadingListView(itemCount: 4, height: 96),
      ),
      Status.failure => SliverFillRemaining(
        hasScrollBody: false,
        child: AppErrorView(
          message: state.errorMessage ?? 'common.error'.tr(),
          onRetry: () => bloc.add(const LoadFinanceListEvent()),
        ),
      ),
      _ => SliverFillRemaining(
        hasScrollBody: false,
        child: bloc.filter.isEmpty
            ? AppEmptyView(
                title: kind.key('empty_title').tr(),
                subtitle: kind.key('empty_sub').tr(),
                icon: kind.isExpense
                    ? Icons.receipt_long_outlined
                    : Icons.savings_outlined,
              )
            : AppEmptyView(
                title: 'finance.empty_filtered_title'.tr(),
                subtitle: 'finance.empty_filtered_sub'.tr(),
                icon: Icons.filter_alt_off_outlined,
              ),
      ),
    };
  }
}
