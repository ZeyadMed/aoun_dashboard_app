import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/warehouse_model.dart';
import '../logic/warehouses_summary_bloc.dart';
import 'warehouse_card.dart';
import 'warehouses_kpis.dart';

/// الملخص بكل حالاته: تحميل، خطأ، فاضي (للمندوب رسالة مخصوصة)، والـ KPIs
/// فوق كروت المخازن مع السحب للتحديث.
class WarehousesBody extends StatelessWidget {
  const WarehousesBody({super.key});

  Future<void> _refresh(WarehousesSummaryBloc bloc) async {
    bloc.add(const LoadWarehousesSummaryEvent(reset: false));
    await bloc.stream.firstWhere((s) => s.status != Status.loading);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WarehousesSummaryBloc, WarehousesSummaryState>(
      builder: (context, state) {
        final bloc = context.read<WarehousesSummaryBloc>();
        final list = state.data ?? const <WarehouseSummary>[];

        if (list.isEmpty) {
          return switch (state.status) {
            Status.initial ||
            Status.loading => const AppLoadingListView(height: 170),
            Status.failure => AppErrorView(
              message: state.errorMessage ?? 'common.error'.tr(),
              onRetry: () => bloc.add(const LoadWarehousesSummaryEvent()),
            ),
            _ => RefreshIndicator(
              onRefresh: () => _refresh(bloc),
              child: const _ScrollableEmpty(),
            ),
          };
        }

        return RefreshIndicator(
          onRefresh: () => _refresh(bloc),
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsetsDirectional.only(
              start: context.contentHorizontalPadding(16.w),
              end: context.contentHorizontalPadding(16.w),
              top: 4.h,
              // مساحة للـ FAB عشان ميغطيش آخر كارت.
              bottom: 96.h,
            ),
            itemCount: list.length + 1,
            separatorBuilder: (_, _) => SizedBox(height: 12.h),
            itemBuilder: (context, index) {
              if (index == 0) return WarehousesKpis(totals: bloc.totals);
              final item = list[index - 1];
              return WarehouseCard(
                item: item,
                onTap: () => context.push(
                  AppRouter.warehouseDetailsPath(item.id),
                  extra: item,
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _ScrollableEmpty extends StatelessWidget {
  const _ScrollableEmpty();

  @override
  Widget build(BuildContext context) {
    final isRep = getIt<PermissionsService>().isInventoryScopedToRepresentative;
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: AppEmptyView(
            title:
                (isRep
                        ? 'warehouses.empty_rep_title'
                        : 'warehouses.empty_title')
                    .tr(),
            subtitle:
                (isRep ? 'warehouses.empty_rep_sub' : 'warehouses.empty_sub')
                    .tr(),
            icon: Icons.warehouse_outlined,
          ),
        ),
      ),
    );
  }
}
