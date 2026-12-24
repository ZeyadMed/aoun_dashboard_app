import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/http/failure.dart';
import '../../../../../../../core/params/params.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/due_installment_model.dart';
import '../../../../shared/due_installment_tile.dart';
import '../logic/due_installments_bloc.dart';

/// الليستة بكل حالاتها: تحميل، خطأ، فاضي، وبيانات بـ Infinite scroll.
class DueInstallmentsBody extends StatelessWidget {
  const DueInstallmentsBody({super.key});

  Future<void> _refresh(DueInstallmentsBloc bloc) async {
    bloc.add(const LoadDueInstallmentsEvent(reset: false));
    await bloc.stream.firstWhere((s) => s.status != Status.loading);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DueInstallmentsBloc,
        BaseState<PaginatedResponse<DueInstallment>>>(
      builder: (context, state) {
        final bloc = context.read<DueInstallmentsBloc>();
        final items = state.data?.data ?? const <DueInstallment>[];

        if (items.isEmpty) {
          return switch (state.status) {
            Status.initial || Status.loading => const AppLoadingListView(),
            Status.failure when state.failure is ForbiddenFailure =>
              const NoPermissionView(),
            Status.failure => AppErrorView(
                message: state.errorMessage ?? 'common.error'.tr(),
                onRetry: () => bloc.add(const LoadDueInstallmentsEvent()),
              ),
            _ => RefreshIndicator(
                onRefresh: () => _refresh(bloc),
                child: const _ScrollableEmpty(),
              ),
          };
        }

        return RefreshIndicator(
          onRefresh: () => _refresh(bloc),
          child: _DueList(items: items, state: state),
        );
      },
    );
  }
}

class _DueList extends StatelessWidget {
  const _DueList({required this.items, required this.state});

  final List<DueInstallment> items;
  final BaseState<PaginatedResponse<DueInstallment>> state;

  bool get _hasMore => state.data?.hasMore ?? false;

  /// بيطلب الصفحة اللي بعدها لما المستخدم يقرّب من الآخر. مش بيعيد
  /// المحاولة لوحده بعد الفشل — المستخدم بيدوس "إعادة المحاولة".
  bool _onScroll(BuildContext context, ScrollNotification notification) {
    if (notification.metrics.extentAfter < 400 &&
        _hasMore &&
        state.status != Status.isLoadingMoreFailure) {
      context
          .read<DueInstallmentsBloc>()
          .add(const LoadMoreDueInstallmentsEvent());
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final showFooter = _hasMore ||
        state.status == Status.isLoadingMore ||
        state.status == Status.isLoadingMoreFailure;
    final horizontal = context.contentHorizontalPadding(16.w);

    return NotificationListener<ScrollNotification>(
      onNotification: (n) => _onScroll(context, n),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsetsDirectional.fromSTEB(
          horizontal,
          8.h,
          horizontal,
          24.h,
        ),
        itemCount: items.length + (showFooter ? 1 : 0),
        separatorBuilder: (_, _) => SizedBox(height: 12.h),
        itemBuilder: (context, index) {
          if (index >= items.length) {
            return LoadMoreIndicator(
              failed: state.status == Status.isLoadingMoreFailure,
              onRetry: () => context
                  .read<DueInstallmentsBloc>()
                  .add(const LoadMoreDueInstallmentsEvent()),
            );
          }
          return DueInstallmentTile(item: items[index]);
        },
      ),
    );
  }
}

/// الحالة الفاضية جوه scroll، عشان السحب للتحديث يشتغل عليها.
class _ScrollableEmpty extends StatelessWidget {
  const _ScrollableEmpty();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: AppEmptyView(
            title: 'home.due.empty_title'.tr(),
            subtitle: 'home.due.empty_sub'.tr(),
            icon: Icons.event_available_outlined,
          ),
        ),
      ),
    );
  }
}
