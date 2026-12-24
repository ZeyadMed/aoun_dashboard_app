import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/enum/status.dart';
import '../../../../../core/extensions/extensions.dart';
import '../../../../../core/helpers/helpers.dart';
import '../../../../../core/router/app_router.dart';
import '../../../../../core/widgets/widgets.dart';
import '../../../models/treasury_operation_model.dart';
import '../logic/treasury_actions_bloc.dart';
import 'logic/treasury_operations_bloc.dart';
import 'operation_day_header.dart';
import 'operation_details_sheet.dart';
import 'operation_edit_sheet.dart';
import 'operation_tile.dart';

/// ليستة الحركات بكل حالاتها، متقسّمة بالأيام وعنوان كل يوم بيثبت فوق
/// وهو بيتسكرول. محتاج [TreasuryOperationsBloc] و[TreasuryActionsBloc] فوقه.
class OperationsBody extends StatelessWidget {
  const OperationsBody({super.key});

  Future<void> _refresh(TreasuryOperationsBloc bloc) async {
    bloc.add(const LoadPageEvent(reset: false));
    await bloc.stream.firstWhere((s) => s.status != Status.loading);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TreasuryOperationsBloc, PagedState<TreasuryOperation>>(
      builder: (context, state) {
        final bloc = context.read<TreasuryOperationsBloc>();
        final items = state.data?.data ?? const <TreasuryOperation>[];

        if (items.isEmpty) {
          return switch (state.status) {
            Status.initial ||
            Status.loading => const AppLoadingListView(height: 110),
            Status.failure => AppErrorView(
              message: state.errorMessage ?? 'common.error'.tr(),
              onRetry: () => bloc.add(const LoadPageEvent()),
            ),
            _ => RefreshIndicator(
              onRefresh: () => _refresh(bloc),
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: AppEmptyView(
                      title: 'operations.empty_title'.tr(),
                      subtitle: 'operations.empty_sub'.tr(),
                      icon: Icons.swap_vert_rounded,
                    ),
                  ),
                ],
              ),
            ),
          };
        }

        final loadMoreFailed = state.status == Status.isLoadingMoreFailure;
        final showFooter =
            bloc.hasMore ||
            state.status == Status.isLoadingMore ||
            loadMoreFailed;
        final horizontal = context.contentHorizontalPadding(16.w);

        return RefreshIndicator(
          onRefresh: () => _refresh(bloc),
          child: NotificationListener<ScrollNotification>(
            onNotification: (n) {
              // مش بيعيد المحاولة لوحده بعد الفشل — المستخدم بيدوس الزرار.
              if (n.metrics.extentAfter < 400 &&
                  bloc.hasMore &&
                  !loadMoreFailed) {
                bloc.add(const LoadMorePageEvent());
              }
              return false;
            },
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    horizontal,
                    0,
                    horizontal,
                    24.h,
                  ),
                  sliver: SliverMainAxisGroup(
                    slivers: [
                      for (final group in _groupByDay(items))
                        SliverMainAxisGroup(
                          slivers: [
                            PinnedHeaderSliver(
                              child: OperationDayHeader(day: group.day),
                            ),
                            SliverList.separated(
                              itemCount: group.items.length,
                              separatorBuilder: (_, _) =>
                                  SizedBox(height: 10.h),
                              itemBuilder: (context, index) => OperationTile(
                                operation: group.items[index],
                                showTreasury: bloc.treasuryId == null,
                                onTap: () =>
                                    _openDetails(context, group.items[index]),
                              ),
                            ),
                          ],
                        ),
                      if (showFooter)
                        SliverToBoxAdapter(
                          child: LoadMoreIndicator(
                            failed: loadMoreFailed,
                            onRetry: () => bloc.add(const LoadMorePageEvent()),
                          ),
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

  Future<void> _openDetails(
    BuildContext context,
    TreasuryOperation operation,
  ) async {
    final action = await OperationDetailsSheet.show(context, operation);
    if (action == null || !context.mounted) return;

    switch (action) {
      case OperationDetailsAction.openContract:
        await context.push(
          AppRouter.contractDetailsPath(operation.referenceId!),
        );
      case OperationDetailsAction.edit:
        await OperationEditSheet.show(context, operation);
      case OperationDetailsAction.delete:
        await _delete(context, operation);
    }
  }

  Future<void> _delete(BuildContext context, TreasuryOperation op) async {
    final actions = context.read<TreasuryActionsBloc>();
    final confirmed = await AppConfirmDialog.show(
      context,
      title: 'treasury_common.delete_confirm_title'.tr(),
      message: 'operations.delete_body'.tr(
        namedArgs: {
          'type': op.referenceType.label,
          'amount': AppFormat.money(op.amount),
        },
      ),
      confirmLabel: 'common.delete'.tr(),
    );
    if (confirmed) {
      actions.add(RunTreasuryActionEvent(DeleteOperationAction(op.id)));
    }
  }

  /// الحركات جاية مترتبة الأحدث الأول، فاليوم بيتقفل أول ما يتغيّر.
  static List<_DayGroup> _groupByDay(List<TreasuryOperation> items) {
    final groups = <_DayGroup>[];
    for (final op in items) {
      final date = op.date;
      final day = date == null
          ? null
          : DateTime(date.year, date.month, date.day);
      if (groups.isEmpty || groups.last.day != day) {
        groups.add(_DayGroup(day, []));
      }
      groups.last.items.add(op);
    }
    return groups;
  }
}

class _DayGroup {
  _DayGroup(this.day, this.items);

  final DateTime? day;
  final List<TreasuryOperation> items;
}
