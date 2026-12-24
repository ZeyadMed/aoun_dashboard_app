import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/app_enums.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../data/client_orders_model_request.dart';
import '../logic/client_orders_bloc.dart';
import 'client_order_actions.dart';
import 'client_order_card.dart';

/// ليستة تبويب واحد ([status]).
///
/// السيرفر مش بيفلتر بالحالة، فالتبويب بيعرض اللي اتحمّل من الحالة دي،
/// والـ footer بيحمّل الصفحة اللي بعدها لوحده أول ما يظهر — عشان تبويب
/// فاضي في أول صفحة يكمّل يدوّر في الصفحات اللي بعدها.
class ClientOrdersBody extends StatelessWidget {
  const ClientOrdersBody({super.key, required this.status});

  final ClientOrderStatus status;

  Future<void> _refresh(ClientOrdersBloc bloc) async {
    bloc.add(const LoadClientOrdersEvent(reset: false));
    await bloc.stream.firstWhere((s) => s.status != Status.loading);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ClientOrdersBloc, ClientOrdersState>(
      builder: (context, state) {
        final bloc = context.read<ClientOrdersBloc>();
        final all = state.data?.data ?? const <ClientOrder>[];
        final orders = all.where((o) => o.status == status).toList();
        final hasMore = state.data?.hasMore ?? false;

        if (all.isEmpty) {
          switch (state.status) {
            case Status.initial || Status.loading:
              return const AppLoadingListView(height: 120);
            case Status.failure:
              return AppErrorView(
                message: state.errorMessage ?? 'common.error'.tr(),
                onRetry: () => bloc.add(const LoadClientOrdersEvent()),
              );
            default:
              break;
          }
        }

        final showFooter = hasMore ||
            state.status == Status.isLoadingMore ||
            state.status == Status.isLoadingMoreFailure;

        return RefreshIndicator(
          onRefresh: () => _refresh(bloc),
          child: orders.isEmpty && !showFooter
              ? _ScrollableEmpty(status: status, searching: bloc.params.search.isNotEmpty)
              : ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsetsDirectional.only(
                    start: context.contentHorizontalPadding(16.w),
                    end: context.contentHorizontalPadding(16.w),
                    top: 8.h,
                    bottom: 24.h,
                  ),
                  itemCount: orders.length + (showFooter ? 1 : 0),
                  separatorBuilder: (_, _) => SizedBox(height: 12.h),
                  itemBuilder: (context, index) {
                    if (index >= orders.length) {
                      return _AutoLoadFooter(
                        // key بعدد العناصر المحمّلة: بعد كل صفحة footer جديد،
                        // فلو لسه ظاهر بيطلب اللي بعدها.
                        key: ValueKey('footer-${status.name}-${all.length}'),
                        failed: state.status == Status.isLoadingMoreFailure,
                        hasMore: hasMore,
                      );
                    }

                    final order = orders[index];
                    return ClientOrderCard(
                      order: order,
                      onTap: () => ClientOrderActions.openDetails(context, order),
                    );
                  },
                ),
        );
      },
    );
  }
}

/// مؤشر التحميل في آخر الليستة، وبيطلب الصفحة اللي بعدها أول ما يتبني.
class _AutoLoadFooter extends StatefulWidget {
  const _AutoLoadFooter({
    super.key,
    required this.failed,
    required this.hasMore,
  });

  final bool failed;
  final bool hasMore;

  @override
  State<_AutoLoadFooter> createState() => _AutoLoadFooterState();
}

class _AutoLoadFooterState extends State<_AutoLoadFooter> {
  @override
  void initState() {
    super.initState();
    // بعد الـ frame عشان منبعتش event للـ bloc أثناء الـ build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.hasMore && !widget.failed) {
        context.read<ClientOrdersBloc>().add(const LoadMoreClientOrdersEvent());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return LoadMoreIndicator(
      failed: widget.failed,
      onRetry: () => context
          .read<ClientOrdersBloc>()
          .add(const LoadMoreClientOrdersEvent()),
    );
  }
}

/// الحالة الفاضية جوه scroll، عشان السحب للتحديث يشتغل عليها.
class _ScrollableEmpty extends StatelessWidget {
  const _ScrollableEmpty({required this.status, required this.searching});

  final ClientOrderStatus status;
  final bool searching;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: AppEmptyView(
            title: searching
                ? 'client_orders.empty_search_title'.tr()
                : 'client_orders.empty_${status.name}'.tr(),
            subtitle: searching
                ? 'client_orders.empty_search_sub'.tr()
                : 'client_orders.empty_sub'.tr(),
            icon: searching ? Icons.search_off : Icons.shopping_bag_outlined,
          ),
        ),
      ),
    );
  }
}
