import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../logic/blacklist_bloc.dart';
import 'blacklist_card.dart';
import '../../../../../../../core/widgets/widgets.dart';

/// محتوى القائمة السوداء بكل حالاتها.
class BlacklistBody extends StatelessWidget {
  const BlacklistBody({super.key});

  Future<void> _refresh(BlacklistBloc bloc) async {
    bloc.add(const LoadBlacklistEvent(reset: false));
    await bloc.stream.firstWhere((s) => s.status != Status.loading);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BlacklistBloc, BlacklistState>(
      builder: (context, state) {
        final bloc = context.read<BlacklistBloc>();
        final clients = state.data?.data ?? const [];

        if (clients.isEmpty) {
          return switch (state.status) {
            Status.initial || Status.loading =>
              const AppLoadingListView(height: 130),
            Status.failure => AppErrorView(
                message: state.errorMessage ?? 'common.error'.tr(),
                onRetry: () => bloc.add(const LoadBlacklistEvent()),
              ),
            _ => RefreshIndicator(
                onRefresh: () => _refresh(bloc),
                child: LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: ConstrainedBox(
                      constraints:
                          BoxConstraints(minHeight: constraints.maxHeight),
                      child: bloc.params.search.isNotEmpty
                          ? AppEmptyView(
                              title: 'clients.empty_search_title'.tr(),
                              subtitle: 'clients.empty_search_sub'.tr(),
                              icon: Icons.search_off,
                            )
                          : AppEmptyView(
                              title: 'clients.blacklist_empty_title'.tr(),
                              subtitle: 'clients.blacklist_empty_sub'.tr(),
                              icon: Icons.verified_user_outlined,
                            ),
                    ),
                  ),
                ),
              ),
          };
        }

        final hasMore = state.data?.hasMore ?? false;
        final loadMoreFailed = state.status == Status.isLoadingMoreFailure;
        final showFooter = hasMore ||
            state.status == Status.isLoadingMore ||
            loadMoreFailed;

        return RefreshIndicator(
          onRefresh: () => _refresh(bloc),
          child: NotificationListener<ScrollNotification>(
            onNotification: (n) {
              if (n.metrics.extentAfter < 400 && hasMore && !loadMoreFailed) {
                bloc.add(const LoadMoreBlacklistEvent());
              }
              return false;
            },
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsetsDirectional.only(
                start: context.contentHorizontalPadding(16.w),
                end: context.contentHorizontalPadding(16.w),
                top: 4.h,
                bottom: 24.h,
              ),
              itemCount: clients.length + (showFooter ? 1 : 0),
              separatorBuilder: (_, _) => SizedBox(height: 12.h),
              itemBuilder: (context, index) {
                if (index >= clients.length) {
                  return LoadMoreIndicator(
                    failed: loadMoreFailed,
                    onRetry: () => bloc.add(const LoadMoreBlacklistEvent()),
                  );
                }
                return BlacklistCard(
                  client: clients[index],
                  onUnavailable: () => AppSnack.error(
                    context,
                    'common.app_not_installed'.tr(),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
